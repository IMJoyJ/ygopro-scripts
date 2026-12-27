--スーパービークロイド－ステルス・ユニオン
-- 效果：
-- 「卡车机人」＋「特快机人」＋「钻头机人」＋「隐形机人」
-- 1回合1次，自己的主要阶段时可以选择场上存在的1只机械族以外的怪兽，当作装备卡使用给这张卡装备。因这个效果有怪兽装备的场合，可以向对方场上的全部怪兽各作1次攻击。这张卡攻击的场合，这张卡的原本攻击力变成一半数值。这张卡攻击守备表示怪兽时，若攻击力超过那个守备力，给与对方基本分那个数值的战斗伤害。
function c3897065.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：「卡车机人」＋「特快机人」＋「钻头机人」＋「隐形机人」，可使用融合代用素材及简易融合等效果
	aux.AddFusionProcCode4(c,61538782,98049038,71218746,984114,true,true)
	-- 1回合1次，自己的主要阶段时可以选择场上存在的1只机械族以外的怪兽，当作装备卡使用给这张卡装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3897065,0))  --"装备"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c3897065.eqtg)
	e1:SetOperation(c3897065.eqop)
	c:RegisterEffect(e1)
	-- 因这个效果有怪兽装备的场合，可以向对方场上的全部怪兽各作1次攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ATTACK_ALL)
	e2:SetCondition(c3897065.atcon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 这张卡攻击守备表示怪兽时，若攻击力超过那个守备力，给与对方基本分那个数值的战斗伤害
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_PIERCE)
	c:RegisterEffect(e3)
	-- 这张卡攻击的场合，这张卡的原本攻击力变成一半数值
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetOperation(c3897065.atkop)
	c:RegisterEffect(e4)
end
-- 装备对象筛选函数：表侧表示、机械族以外、且是自己场上的怪兽或对方场上可以改变控制权的怪兽
function c3897065.eqfilter(c,tp)
	return c:IsFaceup() and not c:IsRace(RACE_MACHINE) and (c:IsControler(tp) or c:IsAbleToChangeControler())
end
-- e1的Target回调：处理对象转移校验、检查魔陷区空位及是否存在可装备目标，并选择对象
function c3897065.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【确认真实脚本缺陷 YGO304】if chkc then 校验缺少自身排除（chkc~=e:GetHandler()），与下方 IsExistingTarget/SelectTarget 排除 e:GetHandler() 不一致；平时本卡为机械族会被 eqfilter 挡掉，但若本卡种族被改为非机械族（如DNA改造手术、不死世界），暗迁士等转对象效果可将对象转移至本卡自身，导致异常尝试将自身装备给自己；应补充 and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c3897065.eqfilter(chkc,tp) end
	-- 检查己方魔法与陷阱区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查双方场上除自身外是否存在至少1只满足 eqfilter 条件的怪兽作为对象
		and Duel.IsExistingTarget(c3897065.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler(),tp) end
	-- 向己方玩家发送选择提示信息：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从双方场上除自身外选择1只满足 eqfilter 条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c3897065.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler(),tp)
end
-- 装备限制判定：该装备卡只能装备给效果的 Owner（即超级交通机人-隐形合体自身）
function c3897065.eqlimit(e,c)
	return e:GetOwner()==c
end
-- e1的Operation回调：再次校验目标状态并将目标怪兽当作装备卡装备给自身，同时授予装备限制与标记效果
function c3897065.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and not tc:IsRace(RACE_MACHINE) and tc:IsRelateToEffect(e) then
		-- 将目标怪兽以保持原表示形式的方式装备给本卡；若装备失败则直接返回
		if not Duel.Equip(tp,tc,c,false) then return end
		-- 将目标怪兽当作装备卡装备给本卡的装备限制效果（仅允许装备给本卡自身）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c3897065.eqlimit)
		tc:RegisterEffect(e1)
		-- 赋予装备卡的标记效果（Code 为本卡卡号 3897065 且无视免疫），用于标识本卡因自身效果装备有怪兽
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e2:SetCode(3897065)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- e2的生效条件：判断本卡是否受到因自身效果装备的怪兽所赋予的标记效果（3897065）影响
function c3897065.atcon(e)
	return e:GetHandler():IsHasEffect(3897065)
end
-- e4的Operation回调：获取本卡当前原本攻击力，并注册在伤害步骤结束前将原本攻击力减半的效果
function c3897065.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local atk=c:GetBaseAttack()
	-- 这张卡攻击的场合，这张卡的原本攻击力变成一半数值（向上取整，持续至伤害步骤结束）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
	e1:SetValue(math.ceil(atk/2))
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
	c:RegisterEffect(e1)
end
