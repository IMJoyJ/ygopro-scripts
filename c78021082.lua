--妖精伝姫を紡ぐ者
-- 效果：
-- 「妖精传姬」怪兽＋魔法师族怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。自己的卡组·除外状态的1只「妖精传姬」怪兽特殊召唤。
-- ②：这张卡在怪兽区域存在的状态，自己把地属性以外的「妖精传姬」怪兽召唤·特殊召唤的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果无效化，卡名当作「妖精王子」使用。
-- ③：场上的「妖精王子」变成魔法师族。
local s,id,o=GetID()
-- 初始化卡片「妖精传姬的编写者」：记述卡名「妖精王子」、启用苏生限制、定义融合素材并注册①②③三个效果
function s.initial_effect(c)
	-- 记录本卡文本上记述了「妖精王子」（19144623）的卡名
	aux.AddCodeList(c,19144623)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：「妖精传姬」怪兽（0x1db）＋魔法师族怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1db),aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),true)
	-- ①：自己主要阶段才能发动。自己的卡组·除外状态的1只「妖精传姬」怪兽特殊召唤。（同时设置这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 为这张卡注册合并延迟事件监听（合并召唤与特殊召唤成功事件），防止②效果在同一连锁内重复触发
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,{EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS})
	-- ②：这张卡在怪兽区域存在的状态，自己把地属性以外的「妖精传姬」怪兽召唤·特殊召唤的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果无效化，卡名当作「妖精王子」使用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"改变卡名"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(custom_code)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- ③：场上的「妖精王子」变成魔法师族。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CHANGE_RACE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	-- 设定③效果的作用对象：卡名为「妖精王子」（19144623）的怪兽
	e3:SetTarget(aux.TargetBoolFunction(Card.IsCode,19144623))
	e3:SetValue(RACE_SPELLCASTER)
	c:RegisterEffect(e3)
end
-- 定义①效果的过滤函数spfilter：筛选表侧（或卡组里侧）的「妖精传姬」怪兽且可被特殊召唤
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x1db) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的发动目标与校验函数sptg：确认主要怪兽区有空位且卡组·除外区存在满足spfilter的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测（chk==0）时检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查自己卡组或除外区是否存在至少1只满足spfilter条件的「妖精传姬」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 登记连锁操作信息：从自己卡组·除外区特殊召唤1只怪兽（对象处理时确定）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
-- 定义①效果的处理函数spop：从卡组·除外区选1只「妖精传姬」怪兽表侧特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己主要怪兽区已无空位则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在卡组·除外区选择1只满足spfilter条件的「妖精传姬」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽特殊召唤到自己场上（表侧表示）
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果触发怪兽过滤函数cfilter：检查是否为自己召唤·特殊召唤的表侧「妖精传姬」且为地属性以外的怪兽（注：第62行存在多属性漏判缺陷）
function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x1db) and c:IsSummonPlayer(tp)
		-- 【真实脚本缺陷 / YGO392】：卡文要求「地属性以外」，但此处使用了 not c:IsAttribute(ATTRIBUTE_EARTH)。依据 ocgcore 的 card_is_attribute 位与实现及官方 FAQ fid=23509，含地属性的多属性怪兽同时视作「地属性以外」，此写法会在遇到地+其他属性的多属性「妖精传姬」怪兽时错误返回false而漏发②效果。应改用 c:IsNonAttribute(ATTRIBUTE_EARTH) 或 c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_EARTH)
		and not c:IsAttribute(ATTRIBUTE_EARTH)
end
-- 定义②效果的发动条件函数discon：确认触发事件不包含这张卡自身，且包含满足cfilter的怪兽
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(s.cfilter,1,nil,tp)
end
-- 定义②效果的对象过滤函数disfilter：筛选对方场上表侧表示、属于效果怪兽，且可被无效化或当前卡名不是「妖精王子」的怪兽
function s.disfilter(c)
	-- 判定目标为表侧效果怪兽，并且尚未处于被无效状态且无法无效（即仍可被无效）或卡名尚不为「妖精王子」
	return c:IsFaceup() and c:IsType(TYPE_EFFECT) and (aux.NegateEffectMonsterFilter(c) or not c:IsCode(19144623))
end
-- 定义②效果的发动目标与校验函数distg：检查本连锁内未发动过并选择对方场上1只满足disfilter的效果怪兽为对象
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.disfilter(chkc) end
	-- 发动检测（chk==0）时检查自身本连锁内未注册防重复标记（id）且对方场上存在合法对象
	if chk==0 then return c:GetFlagEffect(id)==0 and Duel.IsExistingTarget(s.disfilter,tp,0,LOCATION_MZONE,1,nil) end
	c:RegisterFlagEffect(id,RESET_CHAIN,0,1)
	-- 向自己发送选择要无效化怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让自己在对方主要怪兽区选择1只满足disfilter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,s.disfilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 定义②效果的处理函数disop：若对象仍表侧且与本连锁关联，则无效其连锁并付与效果无效化与卡名变更效果
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次发动所指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain()
		and (tc:IsCanBeDisabledByEffect(e) or not tc:IsCode(19144623)) then
		-- 使与目标怪兽tc相关的当前连锁无效化（盖放时重置）
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果无效化（付与EFFECT_DISABLE，不可被无效，离场/盖放等重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果无效化（付与EFFECT_DISABLE_EFFECT，不可被无效，离场/盖放等重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 卡名当作「妖精王子」使用（付与EFFECT_CHANGE_CODE=19144623，不可被无效，离场/盖放等重置）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCode(EFFECT_CHANGE_CODE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		e3:SetValue(19144623)
		tc:RegisterEffect(e3)
	end
end
