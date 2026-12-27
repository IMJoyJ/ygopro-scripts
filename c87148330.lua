--光神テテュス
-- 效果：
-- ①：自己抽卡时，那卡是天使族怪兽的场合，把那张卡给对方观看才能发动。这张卡在场上表侧表示存在的场合，自己从卡组抽1张。
function c87148330.initial_effect(c)
	-- ①：自己抽卡时，那卡是天使族怪兽的场合，把那张卡给对方观看才能发动。这张卡在场上表侧表示存在的场合，自己从卡组抽1张。[脚本缺陷 YGO316] e1 完全省略了 SetCategory，未声明 CATEGORY_DRAW，但 drtg 顶层无条件声明了 CATEGORY_DRAW 且 drop 执行 Duel.Draw，应在注册 e1 时补上 e1:SetCategory(CATEGORY_DRAW)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87148330,0))  --"抽卡"
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_DRAW)
	e1:SetCost(c87148330.drcost)
	e1:SetTarget(c87148330.drtg)
	e1:SetOperation(c87148330.drop)
	c:RegisterEffect(e1)
end
-- 定义卡片筛选函数 filter：检查卡片是否为天使族（RACE_FAIRY）且目前处于非公开状态（not c:IsPublic()）
function c87148330.filter(c)
	return c:IsRace(RACE_FAIRY) and not c:IsPublic()
end
-- 定义发动代价函数 drcost：检查是否由自己抽卡且抽到的卡中存在未公开的天使族怪兽，并将其展示给对方确认后洗切手卡
function c87148330.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return ep==tp and eg:IsExists(c87148330.filter,1,nil) end
	local g=eg:Filter(c87148330.filter,nil)
	if g:GetCount()==1 then
		-- 当本次抽到的未公开天使族怪兽只有1张时，直接将该卡展示给对方玩家确认
		Duel.ConfirmCards(1-tp,g)
		-- 洗切自己的手卡（重置展示状态并隐藏卡片位置）
		Duel.ShuffleHand(tp)
	else
		-- 当本次抽到的未公开天使族怪兽超过1张时，提示自己选择要给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选出的1张天使族怪兽展示给对方玩家确认
		Duel.ConfirmCards(1-tp,sg)
		-- 洗切自己的手卡（重置展示状态并隐藏卡片位置）
		Duel.ShuffleHand(tp)
	end
end
-- 定义目标检测函数 drtg：检查自己能否抽1张卡，设置对象玩家与抽卡数量参数，并声明抽卡操作信息
function c87148330.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己当前可以通过效果抽1张卡（Duel.IsPlayerCanDraw(tp,1)）
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为 1
	Duel.SetTargetParam(1)
	-- [脚本缺陷 YGO316] 声明本次连锁的操作信息为 CATEGORY_DRAW（抽1张卡），但效果 e1 注册时完全省略了 SetCategory，漏写了 CATEGORY_DRAW；会导致依赖 Effect.GetCategory / IsHasCategory 的卡片判定或 AI 逻辑无法识别本效果为抽卡效果。正确写法应在 initial_effect 注册 e1 时添加 e1:SetCategory(CATEGORY_DRAW)。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义效果处理函数 drop：检查自身仍表侧表示存在且与当前效果保持联系后，让对象玩家抽取指定数量的卡
function c87148330.drop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsFacedown() or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 从当前连锁信息中取出预先设定的对象玩家 p 和抽卡数量 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因（REASON_EFFECT）让玩家 p 抽取 d 张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
