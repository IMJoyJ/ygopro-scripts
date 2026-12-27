--No.89 電脳獣ディアブロシス
-- 效果：
-- 7星怪兽×2
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：1回合1次，把这张卡1个超量素材取除才能发动。把对方的额外卡组确认，选那之内的1张里侧表示除外。
-- ②：这张卡战斗破坏怪兽的战斗阶段结束时，以对方墓地1张卡为对象才能发动。那张卡里侧表示除外。
-- ③：对方的卡被里侧表示除外的场合才能发动。把里侧表示除外中的对方的卡数量的卡从对方卡组上面里侧表示除外。
function c95474755.initial_effect(c)
	-- 设定超量召唤手续：使用2只7星怪兽进行超量召唤
	aux.AddXyzProcedure(c,nil,7,2)
	c:EnableReviveLimit()
	-- 对应效果原文：「①：1回合1次，把这张卡1个超量素材取除才能发动。把对方的额外卡组确认，选那之内的1张里侧表示除外。」注册起动效果e1
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95474755,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c95474755.excost)
	e1:SetTarget(c95474755.extg)
	e1:SetOperation(c95474755.exop)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：这张卡战斗破坏怪兽的战斗阶段结束时，以对方墓地1张卡为对象才能发动。那张卡里侧表示除外。」注册战斗阶段结束时触发的诱发选发取对象效果e2。【脚本缺陷】：目标函数grtg声明了chkc参数却缺少if chkc then对象转移校验分支，遇到转移对象等场景时无法校验新对象是否合法
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95474755,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c95474755.grcon)
	e2:SetTarget(c95474755.grtg)
	e2:SetOperation(c95474755.grop)
	c:RegisterEffect(e2)
	-- 配合效果②的记录效果：这张卡以战斗破坏怪兽时（不入连锁且不会被无效），调用regop为其注册持续到战斗阶段结束的标记
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetOperation(c95474755.regop)
	c:RegisterEffect(e3)
	-- 对应效果原文：「③：对方的卡被里侧表示除外的场合才能发动。把里侧表示除外中的对方的卡数量的卡从对方卡组上面里侧表示除外。」注册响应除外事件的诱发选发效果e4（卡名一回合一次）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(95474755,2))
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_REMOVE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,95474755)
	e4:SetCondition(c95474755.dkcon)
	e4:SetTarget(c95474755.dktg)
	e4:SetOperation(c95474755.dkop)
	c:RegisterEffect(e4)
end
-- 记录这张卡为「No.89」超量怪兽（供No.相关卡片检索和判定）
aux.xyz_number[95474755]=89
-- 效果①的发动代价：检查并取除这张卡的1个超量素材
function c95474755.excost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 效果①的目标函数：检查对方额外卡组是否存在至少1张可被里侧表示除外的卡，并登记除外操作信息
function c95474755.extg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定对方额外卡组是否存在至少1张可由tp里侧表示除外的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_EXTRA,1,nil,tp,POS_FACEDOWN) end
	-- 登记当前连锁的操作信息：预计从对方（1-tp）额外卡组除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_EXTRA)
end
-- 效果①的效果处理：获取并向自己公开对方额外卡组，选择1张可里侧表示除外的卡里侧表示除外，之后洗切对方额外卡组
function c95474755.exop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方额外卡组的全部卡片组g
	local g=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
	-- 向发动玩家tp确认对方额外卡组中的所有卡片g
	Duel.ConfirmCards(tp,g,true)
	-- 向发动玩家tp发送选择提示消息（HINTMSG_REMOVE），提示其选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:FilterSelect(tp,Card.IsAbleToRemove,1,1,nil,tp,POS_FACEDOWN)
	-- 以效果原因将选中的卡sg里侧表示除外
	Duel.Remove(sg,POS_FACEDOWN,REASON_EFFECT)
	-- 洗切对方玩家（1-tp）的额外卡组
	Duel.ShuffleExtra(1-tp)
end
-- 给这张卡注册ID为95474755的临时标记（在离场或战斗阶段结束时重置），用于记录本战斗阶段已战斗破坏过怪兽
function c95474755.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(95474755,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
end
-- 效果②的发动条件：检查这张卡是否带有标记95474755（即本战斗阶段曾战斗破坏过怪兽）
function c95474755.grcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(95474755)~=0
end
-- 效果②的目标函数：检查并选择对方墓地1张可里侧表示除外的卡作为对象，并登记除外操作信息。【脚本缺陷】：e2具有EFFECT_FLAG_CARD_TARGET且函数签名带chkc参数，但缺少if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove(tp,POS_FACEDOWN) end对象转移校验；当被对象转移类效果影响时无法按chkc复核目标合法性，应补上该校验分支
function c95474755.grtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查阶段（chk==0）判定对方墓地是否存在至少1张可成为对象且可里侧表示除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil,tp,POS_FACEDOWN) end
	-- 向发动玩家tp发送选择提示消息（HINTMSG_REMOVE），提示其选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家tp从对方墓地选择1张可里侧表示除外的卡并设为当前连锁的对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil,tp,POS_FACEDOWN)
	-- 登记当前连锁的操作信息：预计将所选对象卡g从对方墓地除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_GRAVE)
end
-- 效果②的效果处理：获取当前连锁的对象卡，若仍与效果保持联系则将其里侧表示除外
function c95474755.grop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象卡tc里侧表示除外
		Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
	end
end
-- 过滤函数：判定卡片c是否为里侧表示且控制者为玩家p
function c95474755.dkfilter(c,p)
	return c:IsFacedown() and c:IsControler(p)
end
-- 效果③的发动条件：检查本次除外事件组eg中是否存在对方的里侧表示除外卡
function c95474755.dkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c95474755.dkfilter,1,nil,1-tp)
end
-- 效果③的目标函数：统计对方当前里侧表示除外的卡数ct，获取对方卡组最上方ct张卡，检查ct>0且这些卡全部可里侧表示除外
function c95474755.dktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计对方（1-tp）除外区中里侧表示且控制者为对方的卡片数量ct
	local ct=Duel.GetMatchingGroupCount(c95474755.dkfilter,tp,0,LOCATION_REMOVED,nil,1-tp)
	-- 获取对方（1-tp）卡组最上方的ct张卡组成的卡片组tg
	local tg=Duel.GetDecktopGroup(1-tp,ct)
	if chk==0 then return ct>0
		and tg:FilterCount(Card.IsAbleToRemove,nil,tp,POS_FACEDOWN)==ct end
	-- 登记当前连锁的操作信息：预计从对方卡组除外ct张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,ct,1-tp,LOCATION_DECK)
end
-- 效果③的效果处理：重新统计对方里侧表示除外的卡数ct，若大于0则获取对方卡组上方ct张卡并禁止洗切检测后里侧表示除外
function c95474755.dkop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新统计对方（1-tp）除外区中里侧表示且控制者为对方的卡片数量ct
	local ct=Duel.GetMatchingGroupCount(c95474755.dkfilter,tp,0,LOCATION_REMOVED,nil,1-tp)
	if ct==0 then return end
	-- 获取对方（1-tp）卡组最上方的ct张卡组成的卡片组tg
	local tg=Duel.GetDecktopGroup(1-tp,ct)
	-- 禁止紧接着的除外操作触发卡组洗切检测，确保从卡组顶端直接除外
	Duel.DisableShuffleCheck()
	-- 以效果原因将对方卡组顶端的卡片组tg里侧表示除外
	Duel.Remove(tg,POS_FACEDOWN,REASON_EFFECT)
end
