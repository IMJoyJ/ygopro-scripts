--レインボー・ヴェール
-- 效果：
-- 装备怪兽和对方怪兽进行战斗的场合，只在战斗阶段内那只对方怪兽的效果无效化。
local s,id,o=GetID()
-- 卡片初始化函数：注册装备发动效果e1、无装备对象限制e2、战斗时给对方战斗怪兽打标记的连续效果e3，以及无效化被标记对方怪兽效果的永续效果e4/e5
function c12735388.initial_effect(c)
	-- 装备魔法的发动与装备处理：以场上1只表侧表示怪兽为对象将这张卡装备给它
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c12735388.target)
	e1:SetOperation(c12735388.operation)
	c:RegisterEffect(e1)
	-- 装备对象限制：允许装备给双方场上任意表侧表示怪兽（无控制者限制）
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 战斗触发的辅助连续效果（e3）：在被选为攻击对象时检查是否为装备怪兽与战斗对象交战，并给战斗对手打上战斗阶段内有效的标记
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_BE_BATTLE_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCondition(s.discon1)
	e3:SetOperation(s.disop1)
	c:RegisterEffect(e3)
	-- 永续无效效果（e4/e5）：只要这张卡在魔陷区存在，将带有标记的对方怪兽区怪兽的效果无效化
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_DISABLE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTargetRange(0,LOCATION_MZONE)
	e4:SetTarget(s.distg)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_DISABLE_EFFECT)
	c:RegisterEffect(e5)
end
-- e1的取对象与发动检查：检查双方场上是否存在表侧表示怪兽，选择1只作为装备对象并登记装备操作信息
function c12735388.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查双方场上是否存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向己方玩家发送选择提示：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从双方场上选择1只表侧表示怪兽作为装备对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计将这张卡装备出去
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- e1的处理函数：确认自身与对象均关联且对象仍为表侧表示后，执行装备操作
function c12735388.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为己方控制的装备卡装备给目标怪兽tc
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- e3的触发条件函数：检查装备怪兽是否作为攻击怪兽或被攻击对象正在进行战斗且存在战斗对手
function s.discon1(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 判断装备怪兽ec是攻击方或被攻击方且存在战斗对象；【脚本缺陷/YGO398】装备限制 e2:SetValue(1) 未限定己方怪兽，且此处未校验战斗对象/装备怪兽的控制者（如 ec:IsControler(tp) 或 bc:IsControler(1-tp)）；当装备给对方怪兽或控制权转移时，会误把己方怪兽当作对方怪兽并在 disop1 中错误打上 FlagEffect（虽然 e4/e5 限定了 SetTargetRange(0,LOCATION_MZONE) 在己方场上暂不会立即无效，但同一战斗阶段内转移控制权等场景会误触发无效）
	return ec and (ec==Duel.GetAttacker() or ec==Duel.GetAttackTarget()) and ec:GetBattleTarget()
end
-- e3的处理函数：给装备怪兽的战斗对手注册直到战斗阶段结束重置的标识效果，并立即刷新无效状态
function s.disop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget():GetBattleTarget()
	tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
	-- 手动刷新受这张卡影响的卡片无效状态，使效果无效立刻生效
	Duel.AdjustInstantly(c)
end
-- e4/e5的适用目标判定函数：仅对带有本卡标记（FlagEffect(id)）的怪兽适用无效化
function s.distg(e,c)
	return c:GetFlagEffect(id)~=0
end
