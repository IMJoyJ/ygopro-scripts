--ワイトロード
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：这张卡的卡名只要在墓地存在当作「白骨」使用。
-- ②：自己墓地有「白骨」或「白骨王」存在的场合，把手卡·场上的这张卡送去墓地才能发动。把最多有自己墓地的「白骨」「白骨王」数量的卡从自己卡组上面送去墓地。
-- ③：把墓地的这张卡除外，以自己墓地1只「白骨」或「白骨王」为对象才能发动。那只怪兽特殊召唤。
local s,id,o=GetID()
-- 卡片初始化函数：注册①墓地卡名变更永续效果、②手卡·场上送墓堆墓起动效果（e1）及③墓地除外苏生起动效果（e2）。
function s.initial_effect(c)
	-- ①：这张卡的卡名只要在墓地存在当作「白骨」使用。
	aux.EnableChangeCode(c,32274490,LOCATION_GRAVE)
	-- ②：自己墓地有「白骨」或「白骨王」存在的场合，把手卡·场上的这张卡送去墓地才能发动。把最多有自己墓地的「白骨」「白骨王」数量的卡从自己卡组上面送去墓地。（注：e1设置卡名1回合1次限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"从卡组送去墓地"
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tgcon)
	e1:SetCost(s.tgcost)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	-- ③：把墓地的这张卡除外，以自己墓地1只「白骨」或「白骨王」为对象才能发动。那只怪兽特殊召唤。（注：e2设置卡名1回合1次限制，id+o）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置③效果的发动代价为aux.bfgcost：检查这张卡自身能否作为代价除外，并将墓地的这张卡表侧表示除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ②效果的发动条件：检查自己墓地是否存在至少1只「白骨」或「白骨王」（含在墓地当作「白骨」的其他白骨道领主）。
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 在自己墓地中检索是否存在满足tgfilter条件的卡。
	return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- ②效果的发动代价函数：检查这张卡自身能否作为代价送去墓地，并将手卡或场上的这张卡以代价原因送去墓地。
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() end
	-- 以支付代价原因（REASON_COST）将这张卡送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- 卡名筛选函数：判定卡片卡名是否为「白骨」（32274490）或「白骨王」（36021814）。
function s.tgfilter(c)
	return c:IsCode(32274490,36021814)
end
-- ②效果的目标函数：发动时检查卡组至少有1张卡且自己可以把卡组顶端1张卡送去墓地，并登记卡组送墓（CATEGORY_DECKDES）操作信息。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时（chk==0）确认自己卡组数量大于0且可以至少将卡组顶端1张卡送去墓地。
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 and Duel.IsPlayerCanDiscardDeck(tp,1) end
	-- 登记操作信息：预计从自己卡组把卡送去墓地（数量在结算时确定，故count与param填0）。
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,0)
end
-- ②效果的结算函数：取卡组剩牌数与自己墓地「白骨」「白骨王」总数中的较小值作为上限max（若为0则直接结束），构造从max到1的选项表，让玩家宣言数量后从卡组顶端将对应数量的卡以效果送去墓地。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 计算本次最多可堆墓的数量max：取自己卡组当前卡数与自己墓地「白骨」「白骨王」数量（此时发动代价中送入墓地的自身也当作「白骨」计入）的最小值。
	local max=math.min(Duel.GetFieldGroupCount(tp,LOCATION_DECK,0),Duel.GetMatchingGroupCount(s.tgfilter,tp,LOCATION_GRAVE,0,nil))
	if max==0 then return end
	local t={}
	for i=1,max do
		t[i]=max-i+1
	end
	-- 向自己发送选择提示：请选择要送去墓地的卡的数量。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,2))  --"请选择要送去墓地的卡的数量"
	-- 让玩家从1至max（按倒序排列）中宣言一个整数作为本次从卡组上方送墓的张数。
	local announce=Duel.AnnounceNumber(tp,table.unpack(t))
	-- 以效果原因（REASON_EFFECT）将自己卡组最上面的announce张卡送去墓地。
	Duel.DiscardDeck(tp,announce,REASON_EFFECT)
end
-- 苏生筛选函数：判定卡片卡名是否为「白骨」（32274490）或「白骨王」（36021814），且能否由效果e特殊召唤至tp场上。
function s.spfilter(c,e,tp)
	return c:IsCode(32274490,36021814) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：包含chkc合法性校验（第63行漏传e、tp参数，详见诊断注释），并在chk==0时检查怪兽区空位及墓地除自身外是否存在可特召目标。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷/LUA110] 漏传必用参数导致运行时错误：s.spfilter(c,e,tp) 无空值守卫地将第2、3形参 e、tp 传入 IsCanBeSpecialSummoned(e,0,tp,false,false)，而 ocgcore libcard.cpp:2387 调用 check_param(L, PARAM_TYPE_EFFECT, 2)（非容错），在 chkc 分支被调用（如变更对象效果校验目标合法性）时，因 e 为 nil 会直接抛出 Lua 运行时错误（Parameter 2 should be "Effect".），必须修正为 s.spfilter(chkc,e,tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc) end
	-- 发动时（chk==0）检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时检查自己墓地（排除正在作为代价除外的这张卡e:GetHandler()）是否存在至少1只满足spfilter条件、可成为对象的怪兽。
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler(),e,tp) end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足spfilter条件的怪兽并设为当前连锁的取对象目标（此时自身已在代价中除外，排除参数传nil）。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：预计特殊召唤目标卡组g（1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的结算函数：获取连锁目标怪兽tc，若其仍与当前效果关联，则将其以表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的取对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽tc以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
