--奇跡の代行者 ジュピター
-- 效果：
-- ①：1回合1次，从自己墓地把1只「代行者」怪兽除外，以自己场上1只天使族·光属性怪兽为对象才能发动。那只自己的天使族·光属性怪兽的攻击力直到回合结束时上升800。
-- ②：1回合1次，从手卡丢弃1只天使族怪兽，以除外的1只自己的天使族·光属性怪兽为对象才能发动。那只怪兽特殊召唤。这个效果在场上有「天空的圣域」存在的场合才能发动和处理。
function c28573958.initial_effect(c)
	-- 将「天空的圣域」(56433456) 记录到这张卡的记述卡名列表中
	aux.AddCodeList(c,56433456)
	-- ①：1回合1次，从自己墓地把1只「代行者」怪兽除外，以自己场上1只天使族·光属性怪兽为对象才能发动。那只自己的天使族·光属性怪兽的攻击力直到回合结束时上升800。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(28573958,0))  --"攻击力上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c28573958.atcost)
	e1:SetTarget(c28573958.attg)
	e1:SetOperation(c28573958.atop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，从手卡丢弃1只天使族怪兽，以除外的1只自己的天使族·光属性怪兽为对象才能发动。那只怪兽特殊召唤。这个效果在场上有「天空的圣域」存在的场合才能发动和处理。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(28573958,1))  --"除外怪兽特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c28573958.spcon)
	e2:SetCost(c28573958.spcost)
	e2:SetTarget(c28573958.sptg)
	e2:SetOperation(c28573958.spop)
	c:RegisterEffect(e2)
end
-- ①效果墓地「代行者」怪兽除外代价过滤函数（存在缺陷：缺少 c:IsType(TYPE_MONSTER) 判定，详见第 32 行诊断）
function c28573958.cfilter1(c)
	-- 【真实脚本缺陷/隐患·YGO264】卡文限定从自己墓地把1只「代行者」『怪兽』除外，但此处仅判定了 c:IsSetCard(0x44) 而缺少 c:IsType(TYPE_MONSTER)。一旦「代行者」字段存在或后续扩充魔法·陷阱卡，脚本会误允许将非怪兽卡除外作为发动代价。正确做法：补充 c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0x44) and c:IsAbleToRemoveAsCost()
end
-- ①效果代价检查与支付：确认自己墓地存在满足 cfilter1 的卡，并在发动时选1张表侧表示除外作为代价
function c28573958.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己墓地存在至少1张满足 cfilter1 的「代行者」卡（脚本未限怪兽类型，有隐患）
	if chk==0 then return Duel.IsExistingMatchingCard(c28573958.cfilter1,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向控制者发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1张满足 cfilter1 的「代行者」卡
	local g=Duel.SelectMatchingCard(tp,c28573958.cfilter1,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 以代价原因将所选卡片表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果目标过滤函数：判定怪兽是否为表侧表示的光属性·天使族怪兽
function c28573958.filter1(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY)
end
-- ①效果取对象函数：检查并选择自己场上1只表侧表示的光属性·天使族怪兽作为对象
function c28573958.attg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c28573958.filter1(chkc) end
	-- 发动可行性检查：确认自己怪兽区存在至少1只表侧表示的光属性·天使族怪兽
	if chk==0 then return Duel.IsExistingTarget(c28573958.filter1,tp,LOCATION_MZONE,0,1,nil) end
	-- 向控制者发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只满足 filter1 的怪兽作为本次效果的对象
	Duel.SelectTarget(tp,c28573958.filter1,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果处理函数：获取对象怪兽，若仍表侧表示且与效果相关则使其攻击力直到回合结束时上升800
function c28573958.atop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第一个（唯一）对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只自己的天使族·光属性怪兽的攻击力直到回合结束时上升800。（注册 EFFECT_UPDATE_ATTACK 效果，回合结束及离场等标准条件重置，且不可被无效）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(800)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- ②效果发动条件：检查场地区或场上是否存在「天空的圣域」(56433456) 场地环境
function c28573958.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 调用 Duel.IsEnvironment(56433456) 判定「天空的圣域」是否存在
	return Duel.IsEnvironment(56433456)
end
-- ②效果代价过滤函数：判定手卡是否为天使族且可丢弃的怪兽
function c28573958.cfilter2(c)
	return c:IsRace(RACE_FAIRY) and c:IsDiscardable()
end
-- ②效果代价检查与支付：确认手卡存在可丢弃的天使族怪兽，并在发动时丢弃1张作为代价
function c28573958.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己手卡存在至少1只可丢弃的天使族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c28573958.cfilter2,tp,LOCATION_HAND,0,1,nil) end
	-- 从自己手卡以代价方式丢弃1只天使族怪兽
	Duel.DiscardHand(tp,c28573958.cfilter2,1,1,REASON_COST+REASON_DISCARD)
end
-- ②效果目标过滤函数：判定除外区的卡片是否为表侧表示的光属性·天使族且可特殊召唤的怪兽
function c28573958.filter2(c,e,tp)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果取对象函数：检查自己怪兽区是否有空位且除外区存在可特殊召唤的光属性·天使族怪兽
function c28573958.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and c28573958.filter2(chkc,e,tp) end
	-- 发动可行性检查之一：确认自己主要/怪兽区至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动可行性检查之二：确认自己除外区存在至少1只满足 filter2 的怪兽
		and Duel.IsExistingTarget(c28573958.filter2,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向控制者发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己除外区选择1只满足 filter2 的怪兽作为特殊召唤对象
	local g=Duel.SelectTarget(tp,c28573958.filter2,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：告知引擎本次效果将特殊召唤所选对象怪兽 g
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理函数：再次检查「天空的圣域」是否存在，若存在且目标仍与效果相关则将其特殊召唤
function c28573958.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查场上的「天空的圣域」环境，若已不存在则中止处理
	if not Duel.IsEnvironment(56433456) then return end
	-- 获取本次连锁的第一个（唯一）对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
