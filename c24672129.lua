--香水戦術
-- 效果：
-- ①：1回合1次，宣言1个卡名才能发动。自己卡组最上面的卡给双方确认，宣言的卡的场合，可以让那个种类的以下效果适用。不是的场合，这张卡破坏。
-- ●怪兽：那只怪兽特殊召唤。
-- ●魔法·陷阱：那张卡在自己场上盖放。
-- ②：这张卡被效果破坏的场合才能发动。从自己的卡组·墓地把1只「鹰身」怪兽特殊召唤。
local s,id,o=GetID()
if not CATEGORY_DECK_SPSUMMON then
	CATEGORY_DECK_SPSUMMON=0x800000000
end
-- 注册卡片的发动效果e1、①效果e2以及②效果e3
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，宣言1个卡名才能发动。自己卡组最上面的卡给双方确认，宣言的卡的场合，可以让那个种类的以下效果适用。不是的场合，这张卡破坏。●怪兽：那只怪兽特殊召唤。●魔法·陷阱：那张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"发动"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_SSET+CATEGORY_DECK_SPSUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.dptg)
	e2:SetOperation(s.dpop)
	c:RegisterEffect(e2)
	-- ②：这张卡被效果破坏的场合才能发动。从自己的卡组·墓地把1只「鹰身」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果的对象与宣言卡名函数：检查卡组有卡并让发动玩家宣言1个非额外卡组怪兽卡名
function s.dptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组是否至少有1张卡
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
	-- 向发动玩家提示请宣言一个卡名
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	getmetatable(e:GetHandler()).announce_filter={TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK,OPCODE_ISTYPE,OPCODE_NOT}
	-- 按过滤条件（排除融合·同调·超量·连接）让发动玩家宣言1个卡名
	local ac=Duel.AnnounceCard(tp,table.unpack(getmetatable(e:GetHandler()).announce_filter))
	-- 将宣言的卡号保存为连锁对象参数供结算时比对
	Duel.SetTargetParam(ac)
	-- 登记卡名宣言类别的操作信息
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
end
-- ①效果的结算函数：确认卡组顶1张卡，命中宣言卡名则可选适用对应效果，未命中则破坏自身（存在YGO375及YGO402缺陷）
function s.dpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 结算时若自己卡组已无卡则中止处理
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	-- 将自己卡组最上面的1张卡向双方确认
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上面的1张卡作为卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	-- 读取发动时保存的宣言卡号
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if tc:IsCode(ac) then
		if tc:IsType(TYPE_MONSTER)
			and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 检查自己怪兽区是否至少有1个空位
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 询问发动玩家是否适用特殊召唤该怪兽的效果
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否适用效果？"
			-- 中断效果处理，使后续特殊召唤与确认动作视为不同时处理
			Duel.BreakEffect()
			-- 【脚本缺陷/YGO375】从Duel.GetDecktopGroup获取卡组顶卡后直接调用Duel.SpecialSummon将其移离卡组，但未调用Duel.DisableShuffleCheck()。ocgcore的remove_card在shuffle_check_disabled为false时将置位shuffle_deck_check并在结算后强制洗切卡组，违背OCG仅确认卡组顶后特殊召唤不洗切卡组的规则（同理第64行Duel.SSet也漏调DisableShuffleCheck）
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		elseif tc:IsType(TYPE_SPELL+TYPE_TRAP) and tc:IsSSetable()
			-- 询问发动玩家是否适用在自己场上盖放该魔法·陷阱卡的效果
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否适用效果？"
			-- 中断效果处理，使后续盖放与确认动作视为不同时处理
			Duel.BreakEffect()
			-- 将确认的魔法·陷阱卡在发动玩家场上盖放（另注：此处同样未调用Duel.DisableShuffleCheck()，会触发ocgcore结算后强制洗切卡组）
			Duel.SSet(tp,tc)
		end
	else
		-- 【脚本缺陷/YGO402】e2的Operation直接调用Duel.Destroy破坏自身，但e2:SetCategory仅包含CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_SSET+CATEGORY_DECK_SPSUMMON，遗漏了CATEGORY_DESTROY（也未在dptg登记破坏操作信息），可能导致依赖IsHasCategory(CATEGORY_DESTROY)的效果判定异常
		Duel.Destroy(c,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：判断这张卡是否因效果被破坏
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT)
end
-- 过滤函数：筛选卡名含有「鹰身」且可由本效果特殊召唤的怪兽
function s.rfilter(c,e,tp)
	return c:IsSetCard(0x64) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动条件与操作信息设置函数
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查自己卡组·墓地是否存在符合条件的「鹰身」怪兽
		and Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记操作信息：从自己卡组·墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果的结算函数：从自己卡组·墓地选1只「鹰身」怪兽特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 受王家长眠之谷限制过滤，从自己卡组·墓地选择1只「鹰身」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 将选中的「鹰身」怪兽以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
end
