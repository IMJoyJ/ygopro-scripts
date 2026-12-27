--ライティ・ドライバー
-- 效果：
-- 这张卡可以作为「同调士」调整的代替而成为同调素材。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡召唤成功的场合才能发动。从自己的手卡·卡组·墓地选1只「左起子」特殊召唤。
-- 【静态分析核查：误报/引擎合法惯用法】YGO259 提示脚本未包含「同调士」字段代码 0x1017，但本卡「作为『同调士』调整的代替而成为同调素材」的效果外文本是通过 e2 注册专用标记效果代码 20932152 实现的，由各指定「同调士」调整为素材的同调怪兽脚本检测 IsHasEffect(20932152) 判定，无需直接调用 0x1017。
function c60071928.initial_effect(c)
	-- ①：这张卡召唤成功的场合才能发动。从自己的手卡·卡组·墓地选1只「左起子」特殊召唤。（含卡名1回合1次的使用次数限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(60071928,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,60071928)
	e1:SetTarget(c60071928.sptg)
	e1:SetOperation(c60071928.spop)
	c:RegisterEffect(e1)
	-- 这张卡可以作为「同调士」调整的代替而成为同调素材。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(20932152)
	c:RegisterEffect(e2)
end
-- 定义特殊召唤过滤函数：判断卡片是否为「左起子」（卡号 44935634）且能够通过此效果正常特殊召唤。
function c60071928.spfilter(c,e,tp)
	return c:IsCode(44935634) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的 target 函数：发动前检查自己主要怪兽区是否有空位，且手卡·卡组·墓地是否存在可特殊召唤的「左起子」。
function c60071928.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己的手卡·卡组·墓地中至少有1只满足过滤条件、可特殊召唤的「左起子」。
		and Duel.IsExistingMatchingCard(c60071928.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：声明将从自己手卡·卡组·墓地非取对象地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
-- 定义①效果的 operation 函数：再次检查怪兽区空位，从自己手卡·卡组·墓地选择1只不受王家长眠之谷影响的「左起子」并表侧表示特殊召唤。
function c60071928.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否有空位，若已无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送提示消息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡·卡组·墓地中选出1只满足 spfilter 且不受王家长眠之谷影响的「左起子」。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c60071928.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「左起子」表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
