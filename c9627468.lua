--甲虫合体ゼクスタッガー
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：昆虫族怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡的攻击力上升场上的其他的昆虫族怪兽数量×300。
-- ③：自己·对方的结束阶段发动。双方各自可以从自身的手卡·墓地把1只昆虫族怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手卡特殊召唤诱发效果、②攻击力上升永续效果、③结束阶段双方特召昆虫族怪兽的必发诱发效果
function s.initial_effect(c)
	-- ①：昆虫族怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。（卡名①效果1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力上升场上的其他的昆虫族怪兽数量×300。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	-- ③：自己·对方的结束阶段发动。双方各自可以从自身的手卡·墓地把1只昆虫族怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化。（卡名③效果1回合1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+1)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
end
-- 过滤条件：判断卡片c是否为表侧表示的昆虫族怪兽
function s.spfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT)
end
-- ①效果发动条件：检查本次特殊召唤成功的怪兽组eg中是否存在满足s.spfilter的昆虫族怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter,1,nil)
end
-- ①效果发动时检查：确认自己怪兽区有空位且这张卡可从手卡正常特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区可用空位是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：预计从当前位置特殊召唤这张卡1只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若这张卡仍与效果关联，则将其从手卡以表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果方式将这张卡表侧表示特殊召唤到自己怪兽区
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 计算攻击力上升值：统计双方场上除去自身c以外的表侧表示昆虫族怪兽数量并乘以300
function s.atkval(e,c)
	-- 返回双方怪兽区除去自身c以外满足s.spfilter的怪兽数量乘以300
	return Duel.GetMatchingGroupCount(s.spfilter,0,LOCATION_MZONE,LOCATION_MZONE,c)*300
end
-- ③效果特召过滤：判断卡片c是否为昆虫族怪兽且可被该效果正常特殊召唤
function s.spfilter2(c,e,tp)
	return c:IsRace(RACE_INSECT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果发动时处理：必发效果，无额外发动条件，直接返回true
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- ③效果处理：先让操作方tp决定是否从自身手卡·墓地选择1只昆虫族怪兽准备特殊召唤（注意第70/73行及对方分支第76/79行均存在YGO384缺陷）
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g1=Group.CreateGroup()
	local g2=Group.CreateGroup()
	-- 检查自己玩家tp的怪兽区可用空位是否大于0
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查tp的手卡和墓地是否存在可特殊召唤的昆虫族怪兽（注意此处混合区域未使用aux.NecroValleyFilter）
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
		-- 询问tp是否从手卡·墓地选1只昆虫族怪兽特殊召唤
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否选1只昆虫族怪兽特殊召唤？"
		-- 向tp发送选择特殊召唤怪兽的提示信息（请选择要特殊召唤的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 【真实缺陷 / YGO384】此处（以及第70行存在性检查、第76/79行对方分支）在混合区域 LOCATION_HAND+LOCATION_GRAVE 进行非取对象结算将卡离墓特殊召唤，但未使用 aux.NecroValleyFilter 包裹 s.spfilter2。因王家长眠之谷的 disop 仅在参数严格等于 LOCATION_GRAVE 时才自动无效整个效果，混合区结算须手动过滤；缺乏该过滤会导致王家长眠之谷适用中玩家仍可从墓地选择并特殊召唤昆虫族怪兽。正确思路：将 s.spfilter2 用 aux.NecroValleyFilter(s.spfilter2) 包裹后再传给 IsExistingMatchingCard / SelectMatchingCard。
		g1=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	end
	-- 检查对方玩家1-tp的怪兽区可用空位是否大于0
	if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查1-tp的手卡和墓地是否存在可特殊召唤的昆虫族怪兽（同样存在混合区域未使用aux.NecroValleyFilter的问题）
		and Duel.IsExistingMatchingCard(s.spfilter2,1-tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,1-tp)
		-- 询问1-tp是否从手卡·墓地选1只昆虫族怪兽特殊召唤
		and Duel.SelectYesNo(1-tp,aux.Stringid(id,2)) then  --"是否选1只昆虫族怪兽特殊召唤？"
		-- 向1-tp发送选择特殊召唤怪兽的提示信息（请选择要特殊召唤的卡）
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从1-tp的手卡·墓地选择1只昆虫族怪兽存入g2（同第73行，缺少aux.NecroValleyFilter包裹，王家长眠之谷适用中会允许从墓地非法特召）
		g2=Duel.SelectMatchingCard(1-tp,s.spfilter2,1-tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,1-tp)
	end
	if g1:GetCount()>0 then
		local tc=g1:GetFirst()
		-- 以表侧表示将tp选中的怪兽tc开始分步特殊召唤到tp场上
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽的效果无效化。（为tp特召的怪兽注册EFFECT_DISABLE使其效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化。（为tp特召的怪兽注册EFFECT_DISABLE_EFFECT并设RESET_TURN_SET）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 完成tp选定怪兽的分步特殊召唤结算
		Duel.SpecialSummonComplete()
	end
	if g2:GetCount()>0 then
		local tc=g2:GetFirst()
		-- 以表侧表示将1-tp选中的怪兽tc开始分步特殊召唤到1-tp场上
		Duel.SpecialSummonStep(tc,0,1-tp,1-tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽的效果无效化。（为1-tp特召的怪兽注册EFFECT_DISABLE使其效果无效）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
		-- 这个效果特殊召唤的怪兽的效果无效化。（为1-tp特召的怪兽注册EFFECT_DISABLE_EFFECT并设RESET_TURN_SET）
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_DISABLE_EFFECT)
		e4:SetValue(RESET_TURN_SET)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e4)
		-- 完成1-tp选定怪兽的分步特殊召唤结算
		Duel.SpecialSummonComplete()
	end
end
