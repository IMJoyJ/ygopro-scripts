--カードスキャナー
-- 效果：
-- ①：1回合1次，宣言1个卡的种类（怪兽·魔法·陷阱）才能发动。双方玩家各自把自身卡组最下面的卡给双方确认，宣言的种类的场合，那卡加入自身手卡。不是的场合，确认的卡在自身卡组最上面放置。
-- ②：魔法与陷阱区域的表侧表示的这张卡被对方的效果破坏的场合才能发动。对方选自身1张手卡回到卡组最下面。
local s,id,o=GetID()
-- 注册卡片扫描者的发动效果e1、①效果e2（主要阶段1回合1次起动效果）以及②效果e3（魔陷区表侧表示被对方效果破坏时的诱发选发效果）。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，宣言1个卡的种类（怪兽·魔法·陷阱）才能发动。双方玩家各自把自身卡组最下面的卡给双方确认，宣言的种类的场合，那卡加入自身手卡。不是的场合，确认的卡在自身卡组最上面放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：魔法与陷阱区域的表侧表示的这张卡被对方的效果破坏的场合才能发动。对方选自身1张手卡回到卡组最下面。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.tdcon)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
end
-- 检查①效果能否发动：要求双方卡组都存在至少1张可加入手卡的卡；发动时让己方宣言1个卡的种类并保存为连锁对象参数。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可以加入手卡的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_DECK,0,1,nil)
		-- 检查对方卡组是否存在至少1张可以加入手卡的卡（ocgcore的Card.IsAbleToHand支持可选第2参数指定操作玩家1-tp）。
		and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_DECK,1,nil,1-tp) end
	-- 向己方客户端发送“请选择一个种类”的选择提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CARDTYPE)  --"请选择一个种类"
	-- 让己方玩家宣言1个卡的种类（0=怪兽，1=魔法，2=陷阱），并写入当前连锁的对象参数。
	Duel.SetTargetParam(Duel.AnnounceType(tp))
end
-- ①效果处理：若任意一方卡组为空则直接结束；否则分别取双方卡组最底端(seq=0)的卡向双方确认，匹配宣言种类则关闭洗卡检查并加入各自手卡，否则移动到各自卡组最顶端。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己或对方的卡组数量为0，则不进行后续处理直接返回。
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 or Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)==0 then return end
	-- 获取自己卡组最下面的卡（seq=0代表卡组底端）。
	local sc=Duel.GetFieldCard(tp,LOCATION_DECK,0)
	-- 获取对方卡组最下面的卡（seq=0代表卡组底端）。
	local oc=Duel.GetFieldCard(1-tp,LOCATION_DECK,0)
	-- 将自己卡组最下面的卡向己方确认。
	Duel.ConfirmCards(tp,sc)
	-- 将自己卡组最下面的卡向对方确认。
	Duel.ConfirmCards(1-tp,sc)
	-- 将对方卡组最下面的卡向己方确认。
	Duel.ConfirmCards(tp,oc)
	-- 将对方卡组最下面的卡向对方确认。
	Duel.ConfirmCards(1-tp,oc)
	-- 读取发动时通过SetTargetParam记录的宣言种类数值（0/1/2）。
	local op=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if sc:IsType(1<<op) then
		-- 关闭紧随其后一次操作的卡组洗切检测，避免从卡组底端拿卡触发自动洗卡。
		Duel.DisableShuffleCheck()
		-- 将自己确认的卡作为效果处理加入自己手卡（第2参数为nil表示加入持有者手卡）。
		Duel.SendtoHand(sc,nil,REASON_EFFECT)
	-- 若不是宣言的种类，则将自己确认的卡移动到自己卡组最上面（SEQ_DECKTOP）。
	else Duel.MoveSequence(sc,SEQ_DECKTOP) end
	if oc:IsType(1<<op) then
		-- 关闭紧随其后一次操作的卡组洗切检测，避免从卡组底端拿卡触发自动洗卡。
		Duel.DisableShuffleCheck()
		-- 将对方确认的卡作为效果处理加入对方手卡（ocgcore的Duel.SendtoHand支持可选第4参数指定reason_player为1-tp）。
		Duel.SendtoHand(oc,nil,REASON_EFFECT,1-tp)
	-- 若不是宣言的种类，则将对方确认的卡移动到对方卡组最上面（SEQ_DECKTOP）。
	else Duel.MoveSequence(oc,SEQ_DECKTOP) end
end
-- 检查②效果的发动条件：这张卡破坏前须为自己魔陷区表侧表示的卡，且由对方(rp==1-tp)的效果(REASON_EFFECT)破坏。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
		and rp==1-tp and c:IsReason(REASON_EFFECT)
end
-- 检查②效果能否发动：要求对方手卡至少有1张，并登记“从对方手卡把1张卡返回卡组”的操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
	-- 设置操作信息：预计从对方手卡将1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_HAND)
end
-- ②效果处理：让对方玩家选自身1张手卡回到卡组最下面。（注：第66行Hint发给了错误玩家tp）
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO126】Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)把选择提示发给了己方tp，但第67行实际调用:Select(1-tp,1,1,nil)选择卡片的是对方玩家1-tp。ocgcore(libduel.cpp:3763-3779)会将提示写入core.last_select_hint[playerid]并发给playerid客户端，因此对方看不到“请选择要返回卡组的卡”提示（可能显示旧提示），而己方收到无效提示。应改为Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TODECK)。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 获取对方全部手卡，并让对方玩家从中选择1张。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND):Select(1-tp,1,1,nil)
	-- 将对方选择的1张手卡以REASON_RULE原因返回其持有者卡组最下面（SEQ_DECKBOTTOM）。
	Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_RULE)
end
