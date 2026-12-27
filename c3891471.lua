--サイコ・チューン
-- 效果：
-- 选择自己墓地存在的1只念动力族怪兽，攻击表示特殊召唤。这个效果特殊召唤的怪兽当作调整使用。这张卡不在场上存在时，那只怪兽破坏。那只怪兽从场上离开时这张卡破坏。这张卡被送去墓地时，自己受到这张卡的效果特殊召唤的怪兽等级×400的数值的伤害。
function c3891471.initial_effect(c)
	-- 选择自己墓地存在的1只念动力族怪兽，攻击表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c3891471.target)
	e1:SetOperation(c3891471.operation)
	c:RegisterEffect(e1)
	-- 这张卡不在场上存在时，那只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetOperation(c3891471.desop)
	c:RegisterEffect(e2)
	-- 那只怪兽从场上离开时这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(c3891471.descon2)
	e3:SetOperation(c3891471.desop2)
	c:RegisterEffect(e3)
	-- 这张卡被送去墓地时，自己受到这张卡的效果特殊召唤的怪兽等级×400的数值的伤害。（脚本缺陷[YGO402]：e4未调用SetCategory设置CATEGORY_DAMAGE）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(3891471,0))  --"伤害"
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetTarget(c3891471.damtg)
	e4:SetOperation(c3891471.damop)
	c:RegisterEffect(e4)
	-- 这个效果特殊召唤的怪兽当作调整使用。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_TARGET)
	e5:SetCode(EFFECT_ADD_TYPE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetValue(TYPE_TUNER)
	c:RegisterEffect(e5)
end
-- 定义筛选函数c3891471.filter：检查卡c是否为念动力族且能以表侧攻击表示特殊召唤
function c3891471.filter(c,e,tp)
	return c:IsRace(RACE_PSYCHO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 定义发动效果e1的Target函数c3891471.target：支持chkc转移校验，在chk==0时检查自己怪兽区有空位且墓地存在符合条件的念动力族怪兽
function c3891471.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c3891471.filter(chkc,e,tp) end
	-- 检查自己主要怪兽区可用空格数是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地中是否存在至少1只满足c3891471.filter且可被取对象的念动力族怪兽
		and Duel.IsExistingTarget(c3891471.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只念动力族怪兽作为发动对象
	local g=Duel.SelectTarget(tp,c3891471.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记当前连锁的特殊召唤操作信息，对象为所选怪兽g（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义发动效果e1的Operation函数c3891471.operation：若本卡与对象均有效且对象仍为念动力族，以表侧攻击表示特召并建立永续取对象关联及记录其等级的FlagEffect
function c3891471.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的发动对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsRace(RACE_PSYCHO) then
		local lv=tc:GetLevel()
		-- 使用SpecialSummonStep尝试将tc以表侧攻击表示特殊召唤到自己场上，成功时关联tc并记录其当前等级lv
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
			c:SetCardTarget(tc)
			c:RegisterFlagEffect(3891471,RESET_EVENT+0x17a0000,0,1,lv)
		end
		-- 调用SpecialSummonComplete()完成分解式特殊召唤并触发相关时点
		Duel.SpecialSummonComplete()
	end
end
-- 定义离场破坏函数c3891471.desop：本卡离场时，若永续取对象的怪兽仍在怪兽区则将其破坏
function c3891471.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsLocation(LOCATION_MZONE) then
		-- 将仍在怪兽区的永续对象怪兽tc以效果原因破坏
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- 定义离场自毁条件函数c3891471.descon2：检查离场事件组eg是否包含本卡永续取对象的怪兽tc
function c3891471.descon2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 定义离场自毁函数c3891471.desop2：那只怪兽离场时将本卡自身破坏
function c3891471.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 将本卡自身以效果原因破坏
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- 定义④伤害效果的Target函数c3891471.damtg：检查本卡存在记录等级的FlagEffect，设置目标玩家tp与伤害值lv*400并登记CATEGORY_DAMAGE操作信息
function c3891471.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(3891471)~=0 end
	-- 设置当前连锁的对象玩家为自己（tp）
	Duel.SetTargetPlayer(tp)
	local lv=e:GetHandler():GetFlagEffectLabel(3891471)
	-- 设置当前连锁的对象参数为所记录怪兽等级乘以400的伤害数值
	Duel.SetTargetParam(lv*400)
	-- 登记当前连锁的效果伤害操作信息：预计对玩家tp造成lv*400点伤害（此处已登记OperationInfo，但e4漏设了SetCategory(CATEGORY_DAMAGE)）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,lv*400)
end
-- 定义④伤害效果的Operation函数c3891471.damop：从连锁信息读取对象玩家与伤害数值并给与自己效果伤害
function c3891471.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与伤害数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- [确认缺陷/YGO402] 给与玩家p造成d点效果伤害。错误原因：虽然c3891471.damtg中调用了Duel.SetOperationInfo(0,CATEGORY_DAMAGE,...)，但效果e4定义时完全没有调用e4:SetCategory(CATEGORY_DAMAGE)。实战影响：依赖effect:IsHasCategory(CATEGORY_DAMAGE)检测伤害效果的卡片无法正确识别本效果属于给与伤害的效果。正确思路：在e4初始化时补充e4:SetCategory(CATEGORY_DAMAGE)。
	Duel.Damage(p,d,REASON_EFFECT)
end
