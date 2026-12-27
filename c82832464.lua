--ネフティスの覚醒
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「奈芙提斯」怪兽的攻击力上升300。
-- ②：魔法与陷阱区域的表侧表示的这张卡被效果破坏送去墓地的场合才能发动。从自己的手卡·卡组·墓地选1只「奈芙提斯」怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段破坏。
function c82832464.initial_effect(c)
	-- 永续陷阱卡发动处理（允许在非伤害计算后的伤害步骤发动）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 设置卡片发动条件为aux.dscon：允许在伤害计算前的伤害步骤内发动。
	e1:SetCondition(aux.dscon)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「奈芙提斯」怪兽的攻击力上升300。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	-- 设置①效果e2的适用对象为字段属于「奈芙提斯」（0x11f）的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x11f))
	e2:SetValue(300)
	c:RegisterEffect(e2)
	-- ②：魔法与陷阱区域的表侧表示的这张卡被效果破坏送去墓地的场合才能发动。从自己的手卡·卡组·墓地选1只「奈芙提斯」怪兽特殊召唤。（注：e3省略了SetCategory(CATEGORY_SPECIAL_SUMMON)，详见id 10说明）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(82832464,0))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,82832464)
	e3:SetCondition(c82832464.spcon)
	e3:SetTarget(c82832464.sptg)
	e3:SetOperation(c82832464.spop)
	c:RegisterEffect(e3)
end
-- 定义②效果的发动条件函数spcon：检查这张卡送墓前位于魔法与陷阱区域、为表侧表示且因效果破坏送去墓地。
function c82832464.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP)
		and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT)
end
-- 定义②效果的对象/处理检查函数sptg：检查自己怪兽区有空位且手卡·卡组·墓地存在可特殊召唤的「奈芙提斯」怪兽。
function c82832464.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查条件：自己主要怪兽区有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查条件：自己的卡组·手卡·墓地中存在至少1只满足spfilter的「奈芙提斯」怪兽。
		and Duel.IsExistingMatchingCard(c82832464.spfilter,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 【真实脚本缺陷 / YGO316】此处在顶层无条件声明了CATEGORY_SPECIAL_SUMMON的操作信息，但效果e3注册时完全省略了e3:SetCategory(CATEGORY_SPECIAL_SUMMON)。这会导致依赖Effect:IsHasCategory(CATEGORY_SPECIAL_SUMMON)的卡片效果（如部分对应特召的无效效果或AI判定）无法正确识别e3是特殊召唤效果。正确写法：在e3注册处补充e3:SetCategory(CATEGORY_SPECIAL_SUMMON)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE)
end
-- 定义特殊召唤过滤函数spfilter：筛选属于「奈芙提斯」字段且能被此效果正规特殊召唤的怪兽。
function c82832464.spfilter(c,e,tp)
	return c:IsSetCard(0x11f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的处理函数spop：从自己卡组·手卡·墓地选1只「奈芙提斯」怪兽（受王家长眠之谷过滤）特殊召唤，并为其注册结束阶段破坏的延迟辅助效果。
function c82832464.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区是否有空位，若无空位则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送提示消息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己的卡组·手卡·墓地选择1只满足spfilter且不受王家长眠之谷影响的「奈芙提斯」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c82832464.spfilter),tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若选出了怪兽tc且将其特殊召唤到自己场上表侧表示成功，则进入后续结束阶段自毁登记逻辑。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		local fid=e:GetHandler():GetFieldID()
		tc:RegisterFlagEffect(82832464,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果特殊召唤的怪兽在结束阶段破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabel(fid)
		e1:SetLabelObject(tc)
		e1:SetCondition(c82832464.descon)
		e1:SetOperation(c82832464.desop)
		-- 将结束阶段破坏该特殊召唤怪兽的永续辅助效果注册给玩家tp。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义结束阶段破坏辅助效果的条件函数descon：校验目标怪兽上的标记值是否匹配，若怪兽已离场或被重置则注销此效果并返回false。
function c82832464.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(82832464)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 定义结束阶段破坏辅助效果的处理函数desop：破坏此前记录的特殊召唤怪兽。
function c82832464.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果破坏原因破坏LabelObject中记录的那只特殊召唤怪兽。
	Duel.Destroy(e:GetLabelObject(),REASON_EFFECT)
end
