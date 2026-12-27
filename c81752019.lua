--花札衛－松－
-- 效果：
-- 「花札卫-松-」的①的效果1回合只能使用1次。
-- ①：这张卡召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽以外的场合，那张卡送去墓地。
-- ②：这张卡被战斗或者对方的效果破坏送去墓地的场合才能发动。自己从卡组抽1张。
function c81752019.initial_effect(c)
	-- 「花札卫-松-」的①的效果1回合只能使用1次。①：这张卡召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽以外的场合，那张卡送去墓地。（注：drop1在抽到非「花札卫」怪兽时会调用Duel.SendtoGrave送墓，但e1:SetCategory仅设置了CATEGORY_DRAW，未包含CATEGORY_TOGRAVE，详情见第37行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,81752019)
	e1:SetTarget(c81752019.drtg1)
	e1:SetOperation(c81752019.drop1)
	c:RegisterEffect(e1)
	-- ②：这张卡被战斗或者对方的效果破坏送去墓地的场合才能发动。自己从卡组抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCondition(c81752019.drcon2)
	e2:SetTarget(c81752019.drtg2)
	e2:SetOperation(c81752019.drop2)
	c:RegisterEffect(e2)
end
-- ①效果的目标函数：因是必发诱发效果，发动时无需前置可抽卡检查（chk==0直接返回true），设定抽卡对象玩家、抽卡数量与操作信息
function c81752019.drtg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 登记当前连锁的抽卡操作信息（玩家tp抽1张卡）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：读取目标玩家与抽卡数并抽1张卡，确认后若不是「花札卫」怪兽则送去墓地，最后洗切手卡
function c81752019.drop1(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因让玩家p抽d张卡，若实际抽卡数为0（如被禁止抽卡）则直接结束处理
	if Duel.Draw(p,d,REASON_EFFECT)==0 then return end
	-- 获取上一次抽卡操作实际抽到的那张卡
	local tc=Duel.GetOperatedGroup():GetFirst()
	-- 向对方展示抽到的这张卡（完成给双方确认）
	Duel.ConfirmCards(1-tp,tc)
	if not (tc:IsSetCard(0xe6) and tc:IsType(TYPE_MONSTER)) then
		-- 若抽到的不是「花札卫」怪兽，则以效果原因将其送去墓地。【静态分析YGO402核实】：e1:SetCategory仅写了CATEGORY_DRAW而未包含CATEGORY_TOGRAVE。由于送墓仅在抽到非「花札卫」怪兽时才会执行（属于基于随机抽卡结果的条件分支），ocgcore引擎不会因此阻止送墓或影响灰流丽等对CATEGORY_DRAW的对应，但在分类元数据上确有缺漏，影响按CATEGORY_TOGRAVE检索/判断效果的AI或脚本；若要消除警告可在e1:SetCategory中补上+CATEGORY_TOGRAVE
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
	-- 洗切自己的手卡（重置手卡顺序及洗卡检测状态）
	Duel.ShuffleHand(tp)
end
-- ②效果的发动条件函数：判断这张卡是否因战斗被破坏，或作为自己原本控制的卡因对方的效果被破坏
function c81752019.drcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_BATTLE)
		or (rp==1-tp and c:IsReason(REASON_DESTROY) and c:IsPreviousControler(tp))
end
-- ②效果的目标函数：检查自己是否能抽1张卡，并登记对象玩家、抽卡数量及抽卡操作信息
function c81752019.drtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否满足抽1张卡的条件（不能因效果抽卡时不可发动）
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 登记当前连锁的抽卡操作信息（玩家tp抽1张卡）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：读取对象玩家与抽卡数并执行抽1张卡
function c81752019.drop2(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因让玩家p抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
