--疫病
-- 效果：
-- 战士族·兽战士族·魔法师族怪兽才能装备。装备怪兽的攻击力变成0。此外，每次自己的准备阶段，给与装备怪兽的控制者500分伤害。
function c62472614.initial_effect(c)
	-- 战士族·兽战士族·魔法师族怪兽才能装备。（作为装备魔法卡发动并取对象装备。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c62472614.target)
	e1:SetOperation(c62472614.operation)
	c:RegisterEffect(e1)
	-- 装备怪兽的攻击力变成0。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_SET_ATTACK)
	e2:SetValue(0)
	c:RegisterEffect(e2)
	-- 装备对象限制效果：只允许装备给战士族·兽战士族·魔法师族怪兽。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c62472614.eqlimit)
	c:RegisterEffect(e3)
	-- 此外，每次自己的准备阶段，给与装备怪兽的控制者500分伤害。（【真实脚本缺陷 / YGO402】效果 e4 漏设 e4:SetCategory(CATEGORY_DAMAGE)。）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(62472614,0))  --"伤害"
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c62472614.damcon)
	e4:SetTarget(c62472614.damtg)
	e4:SetOperation(c62472614.damop)
	c:RegisterEffect(e4)
end
-- 定义装备限制函数 c62472614.eqlimit：仅允许种族为战士族、兽战士族或魔法师族的怪兽被这张卡装备。
function c62472614.eqlimit(e,c)
	return c:IsRace(RACE_WARRIOR+RACE_BEASTWARRIOR+RACE_SPELLCASTER)
end
-- 定义装备对象筛选函数 c62472614.filter：检查怪兽是否为表侧表示且种族为战士族、兽战士族或魔法师族。
function c62472614.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR+RACE_BEASTWARRIOR+RACE_SPELLCASTER)
end
-- 定义发动检查与取对象函数 c62472614.target：检查并选择双方场上1只满足 filter 的表侧怪兽作为装备对象，并设置装备操作信息。
function c62472614.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and c62472614.filter(chkc) end
	-- 发动前确认双方怪兽区存在至少1只满足 filter 且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c62472614.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择要装备的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方场上选择1只满足 filter 的怪兽作为装备对象。
	Duel.SelectTarget(tp,c62472614.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：声明将把这张卡装备给对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义装备魔法发动的处理函数 c62472614.operation：若自身与对象怪兽均仍有效且对象为表侧表示，则将这张卡装备给对象怪兽。
function c62472614.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时所取的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 执行装备操作，将这张卡作为自己的装备卡装备给对象怪兽 tc。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 定义伤害效果的发动条件 c62472614.damcon：当前是自己的回合（配合 EVENT_PHASE+PHASE_STANDBY 限定在自己的准备阶段）。
function c62472614.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者 tp。
	return Duel.GetTurnPlayer()==tp
end
-- 定义伤害效果的发动检查函数 c62472614.damtg：必发效果恒返回 true，记录装备怪兽控制者为对象玩家、伤害参数为500并声明伤害操作信息。
function c62472614.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local damp=e:GetHandler():GetEquipTarget():GetControler()
	-- 将当前连锁的对象玩家设置为装备怪兽的控制者。
	Duel.SetTargetPlayer(damp)
	-- 将当前连锁的对象参数设置为500（伤害值）。
	Duel.SetTargetParam(500)
	-- 设置操作信息：声明将给予装备怪兽控制者500点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,damp,500)
end
-- 定义伤害效果的处理函数 c62472614.damop：重新读取装备怪兽控制者与伤害参数并给予效果伤害（另注：此处未对 GetEquipTarget() 做判空，若处理时脱离装备对象有报错风险）。
function c62472614.damop(e,tp,eg,ep,ev,re,r,rp)
	local damp=e:GetHandler():GetEquipTarget():GetControler()
	-- 从当前连锁信息中读取伤害数值参数 d（500）。
	local d=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	-- 以效果伤害给予装备怪兽控制者 d 点伤害。【真实脚本缺陷 / YGO402】发动型效果 e4 调用了 Duel.Damage（且 damtg 已设置 CATEGORY_DAMAGE 的操作信息），但注册 e4 时漏掉了 e4:SetCategory(CATEGORY_DAMAGE)，导致依赖 Effect.IsHasCategory(CATEGORY_DAMAGE) 的检测无法识别 e4 为效果伤害效果；应为 e4 补充 e4:SetCategory(CATEGORY_DAMAGE)。
	Duel.Damage(damp,d,REASON_EFFECT)
end
