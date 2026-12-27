--スネークアイ追走劇
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从自己的手卡·卡组·墓地把1只「迪亚贝尔斯塔尔」怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
-- ②：自己·对方的结束阶段，把墓地的这张卡除外，以自己场上1张当作永续魔法卡使用的怪兽卡为对象才能发动。那张卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册①从手卡·卡组·墓地将「迪亚贝尔斯塔尔」怪兽当作永续魔法表侧放置的发动效果（1回合1次），以及②结束阶段除外墓地自身从自己场上特殊召唤当作永续魔法使用的怪兽卡的墓地诱发效果（1回合1次）
function s.initial_effect(c)
	-- ①：从自己的手卡·卡组·墓地把1只「迪亚贝尔斯塔尔」怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。（注：本卡名①②1回合各能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"当作永续魔法卡放置"
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己·对方的结束阶段，把墓地的这张卡除外，以自己场上1张当作永续魔法卡使用的怪兽卡为对象才能发动。那张卡特殊召唤。（注：本卡名①②1回合各能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	-- 设置效果②的发动代价：将墓地的这张卡自身表侧除外（使用通用aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.spstg)
	e2:SetOperation(s.spsop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数filter1：筛选卡名字段为「迪亚贝尔斯塔尔」(0x119b)、为怪兽卡且未被禁止使用的卡
function s.filter1(c)
	return c:IsSetCard(0x119b) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
-- 效果①的target回调：发动前检查自己魔法与陷阱区域有足够空位（若从手卡或墓地发动需预留本卡自身占用的1格），且手卡·卡组·墓地存在满足filter1的怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己魔法与陷阱区域当前可用的空格数
		local ct=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then ct=ct-1 end
		-- 校验自己的手卡·卡组·墓地是否存在满足filter1的「迪亚贝尔斯塔尔」怪兽，且魔法与陷阱区域有可用空位（ct>0）
		return Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,nil) and ct>0
	end
end
-- 效果①的operation回调：确认魔陷区仍有空位后，从手卡·卡组·墓地选择1只「迪亚贝尔斯塔尔」怪兽置入原本持有者的魔法与陷阱区域，并附加变为永续魔法卡的效果（注：混合区域选卡未包裹aux.NecroValleyFilter，存在YGO384缺陷）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时若自己魔法与陷阱区域已无空位，则直接中止效果处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己发送选择提示信息「请选择要放置到场上的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 【脚本缺陷/YGO384】此处在混合区域LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE中进行非取对象选卡并置入场上（将卡离墓），但未对s.filter1包裹aux.NecroValleyFilter（或调用NecroValleyNegateCheck）；由于王家长眠之谷的disop仅在区域参数严格等于LOCATION_GRAVE时自动无效，导致王家长眠之谷适用中玩家仍可从墓地选取并放置「迪亚贝尔斯塔尔」怪兽，违背裁定。应改为aux.NecroValleyFilter(s.filter1)
	local g=Duel.SelectMatchingCard(tp,s.filter1,tp,LOCATION_DECK+LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的「迪亚贝尔斯塔尔」怪兽表侧表示移动到其原本持有者的魔法与陷阱区域并启用其效果
		Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true)
		-- 那只怪兽当作永续魔法卡使用（通过不可无效的单体EFFECT_CHANGE_TYPE将其种类改为永续魔法，离场或里侧表示时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
-- 定义过滤函数sfilter：筛选原本种类为怪兽、当前种类为永续魔法、表侧表示且能被特殊召唤的卡
function s.sfilter(c,e,tp)
	return c:GetOriginalType()&TYPE_MONSTER>0 and c:GetType()&TYPE_CONTINUOUS+TYPE_SPELL==TYPE_CONTINUOUS+TYPE_SPELL
		and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的target回调：校验对象转移、确认自己怪兽区有空位并选择自己场上1张当作永续魔法卡使用的怪兽卡作为对象（注：chkc分支缺少控制者限定，存在YGO304缺陷）
function s.spstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验if chkc仅检查了chkc:IsOnField() and s.sfilter(chkc,e,tp)，缺少单侧控制者限定chkc:IsControler(tp)，与下方Duel.IsExistingTarget/SelectTarget仅限自己场上（LOCATION_ONFIELD,0）以及卡文「以自己场上1张……为对象」矛盾；若发生对象转移则可能错误允许指向对方场上的卡。应补充and chkc:IsControler(tp)
	if chkc then return chkc:IsOnField() and s.sfilter(chkc,e,tp) end
	-- 发动前校验自己怪兽区域是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时校验自己场上是否存在至少1张满足sfilter的当作永续魔法卡使用的怪兽卡可作为对象
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_ONFIELD,0,1,nil,e,tp) end
	-- 向自己发送选择提示信息「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己场上选择1张满足sfilter的卡作为特殊召唤对象
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_ONFIELD,0,1,1,nil,e,tp)
	-- 声明当前连锁将特殊召唤已选中的对象卡g（1张）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果②的operation回调：获取对象卡，若仍与本效果关联则以表侧表示特殊召唤到自己场上
function s.spsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与本效果关联，则将其以表侧表示特殊召唤到自己怪兽区域
	if tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
