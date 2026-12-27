--シンクロ・トランスミッション
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段才能发动。进行1只同调怪兽的同调召唤。
-- ②：自己主要阶段，把这个回合没有送去墓地的这张卡从墓地除外，以自己墓地1只同调怪兽为对象才能发动。那只怪兽回到额外卡组。那之后，自己抽1张。
function c35817848.initial_effect(c)
	-- ①：自己·对方的主要阶段才能发动。进行1只同调怪兽的同调召唤。（含卡名①效果1回合1次限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCountLimit(1,35817848)
	e1:SetCondition(c35817848.sccon)
	e1:SetTarget(c35817848.sctg)
	e1:SetOperation(c35817848.scop)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段，把这个回合没有送去墓地的这张卡从墓地除外，以自己墓地1只同调怪兽为对象才能发动。那只怪兽回到额外卡组。那之后，自己抽1张。（含卡名②效果1回合1次限制；缺陷提示：tdtg 的 chk==0 分支缺少 Duel.IsPlayerCanDraw(tp,1) 检查，无法抽卡时可能非法空发。）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,35817849)
	e2:SetCondition(c35817848.tdcon)
	-- 设置发动代价：将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c35817848.tdtg)
	e2:SetOperation(c35817848.tdop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件函数：限定在自己或对方的主要阶段
function c35817848.sccon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处阶段
	local ph=Duel.GetCurrentPhase()
	return (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end
-- ①效果发动检测与目标设定函数：检查额外卡组是否存在可同调召唤的同调怪兽并登记特殊召唤操作信息
function c35817848.sctg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查额外卡组是否至少有1只可以用当前场上素材进行同调召唤的同调怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,1,nil,nil) end
	-- 登记从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果处理函数：获取所有可同调召唤的同调怪兽，让玩家选1只并立即执行同调召唤
function c35817848.scop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取额外卡组中当前可被同调召唤的所有同调怪兽卡片组
	local g=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,nil)
	if g:GetCount()>0 then
		-- 向自己发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 以玩家选择的怪兽为对象，使用场上素材进行同调召唤
		Duel.SynchroSummon(tp,sg:GetFirst(),nil)
	end
end
-- ②效果发动条件函数：不是送去墓地的回合，且在自己的主要阶段1或主要阶段2
function c35817848.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查是否满足 aux.exccon(e)（非送墓回合）、当前为自己回合且处于主要阶段1或2
	return aux.exccon(e) and Duel.GetTurnPlayer()==tp and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
-- 过滤函数：筛选可回到额外卡组的同调怪兽
function c35817848.tdfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsAbleToExtra()
end
-- ②效果发动检测与取对象函数：选择自己墓地1只同调怪兽为对象，并登记回额外卡组与抽卡操作信息（【静态诊断确认：真实脚本缺陷 / YGO360】chk==0 未检查 Duel.IsPlayerCanDraw(tp,1)。）
function c35817848.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c35817848.tdfilter(chkc) end
	-- 检查自己墓地是否存在可回额外卡组的对象同调怪兽（缺陷：此处漏写了 and Duel.IsPlayerCanDraw(tp,1)，卡组为0或受禁止抽卡效果影响时仍可发动）
	if chk==0 then return Duel.IsExistingTarget(c35817848.tdfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家选择自己墓地1只符合条件的同调怪兽作为连锁对象
	local g=Duel.SelectTarget(tp,c35817848.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记将对象怪兽返回额外卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
	-- 登记自己抽1张卡的操作信息（【静态诊断确认：真实脚本缺陷 / YGO360】②效果的「那之后，自己抽1张」为必发后续处理，tdtg 顶层无条件声明了 CATEGORY_DRAW 且 tdop 执行 Duel.Draw，但 chk==0 缺少 Duel.IsPlayerCanDraw(tp,1) 检查，导致卡组为0或受不能抽卡效果限制时可能出现非法空发；正确写法是在 chk==0 中补上 and Duel.IsPlayerCanDraw(tp,1)。）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理函数：若对象仍在墓地与效果关联，先将其返回额外卡组，中断效果处理后再抽1张卡
function c35817848.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽是否仍与效果关联，并将其以效果原因返回额外卡组（SEQ_DECKTOP 对额外怪兽即回到额外卡组）；成功则进入抽卡处理
	if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)~=0 then
		-- 中断效果处理，使「回到额外卡组」与「抽1张」视为不同时处理
		Duel.BreakEffect()
		-- 自己以效果原因抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
