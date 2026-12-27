--花札衛－牡丹に蝶－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-牡丹上蝴蝶-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，从对方卡组上面把3张卡确认，用喜欢的顺序回到卡组上面或下面。不是的场合，那张卡送去墓地。
-- ②：把场上的这张卡作为同调素材的场合，可以把包含这张卡的全部同调素材怪兽当作2星怪兽使用。
function c57261568.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-牡丹上蝴蝶-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c57261568.hspcon)
	e1:SetTarget(c57261568.hsptg)
	e1:SetOperation(c57261568.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，从对方卡组上面把3张卡确认，用喜欢的顺序回到卡组上面或下面。不是的场合，那张卡送去墓地。（注意：e2:SetCategory(CATEGORY_DRAW) 漏写了 CATEGORY_TOGRAVE，见第88行缺陷说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(57261568,0))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c57261568.target)
	e2:SetOperation(c57261568.operation)
	c:RegisterEffect(e2)
	-- ②：把场上的这张卡作为同调素材的场合，可以把包含这张卡的全部同调素材怪兽当作2星怪兽使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_SYNCHRO_MATERIAL_CUSTOM)
	e3:SetTarget(c57261568.syntg)
	e3:SetValue(1)
	e3:SetOperation(c57261568.synop)
	c:RegisterEffect(e3)
	-- 为自身注册「花札卫」全员可作2星同调素材相关的自定义标记效果（代码 89818984，仅在怪兽区且仅作自身范围生效）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(89818984)
	e4:SetRange(LOCATION_MZONE)
	c:RegisterEffect(e4)
end
-- 过滤可用于特殊召唤手续解放的怪兽：非「花札卫-牡丹上蝴蝶-」的「花札卫」怪兽，解放后自己至少有1个可用怪兽区，且为己方卡或表侧表示
function c57261568.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and not c:IsCode(57261568)
		-- 检查解放该怪兽后自己怪兽区是否有空位，以及该卡属于己方控制或为表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续的成立条件：检查是否存在1只符合 hspfilter 且可用于特殊召唤原因解放的怪兽
function c57261568.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上·手卡范围内是否存在至少1只满足 hspfilter 的可解放怪兽（以 REASON_SPSUMMON 判定）
	return Duel.CheckReleaseGroupEx(tp,c57261568.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续的目标选择函数：让玩家选择1只符合条件的解放怪兽并存至 LabelObject（取消则返回 false）
function c57261568.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取己方场上可解放（REASON_SPSUMMON，不含手卡）的卡片组并按 hspfilter 过滤
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c57261568.hspfilter,nil,tp)
	-- 向己方客户端发送选择提示：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：将之前选定的怪兽以特殊召唤理由解放
function c57261568.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以 REASON_SPSUMMON 解放所选的「花札卫」怪兽
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果的发动检测与操作信息登记（必发效果 chk==0 恒为 true）：设置目标玩家为己方、抽卡数为1并登记 CATEGORY_DRAW
function c57261568.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将本次连锁的目标玩家设为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的目标参数（抽卡数量）设为 1
	Duel.SetTargetParam(1)
	-- 登记本次连锁包含自己从卡组抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：抽1张给对方确认，若是「花札卫」怪兽则确认并重排对方卡组顶最多3张放回顶部或底部，否则送去墓地，最后洗切手卡
function c57261568.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁读取目标玩家 p 与抽卡数量 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因抽 d 张卡，并确认至少抽到了1张
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 取得刚才实际抽到的那张卡
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将抽到的卡给对方确认（己方已通过抽卡看到）
		Duel.ConfirmCards(1-tp,tc)
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			-- 计算实际要确认的对方卡组顶部卡片数量（3张与对方卡组剩余数取较小值）
			local ct=math.min(3,Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0))
			if ct==0 then return end
			-- 中断效果处理，使抽卡与确认对方卡组顶视为不同时发生
			Duel.BreakEffect()
			-- 取得对方卡组最上方 ct 张卡
			local g=Duel.GetDecktopGroup(1-tp,ct)
			-- 将对方卡组顶部的 ct 张卡给己方确认
			Duel.ConfirmCards(tp,g)
			-- 让己方选择将这 ct 张卡回到对方卡组上面还是下面
			local opt=Duel.SelectOption(tp,aux.Stringid(57261568,1),aux.Stringid(57261568,2))  --"回到卡组上面/回到卡组下面"
			-- 让己方对对方卡组顶部的 ct 张卡按喜欢的顺序排序
			Duel.SortDecktop(tp,1-tp,ct)
			if opt==1 then
				for i=1,ct do
					-- 每次取出对方卡组最上方1张卡（用于循环移至卡组底）
					local mg=Duel.GetDecktopGroup(1-tp,1)
					-- 将该卡移动到对方卡组最下方（SEQ_DECKBOTTOM），循环 ct 次以保持排序后顺序置底
					Duel.MoveSequence(mg:GetFirst(),SEQ_DECKBOTTOM)
				end
			end
		else
			-- 中断效果处理，使抽卡与送去墓地视为不同时发生
			Duel.BreakEffect()
			-- 【缺陷 YGO402】抽到的卡不是「花札卫」怪兽时将其送去墓地；但第19行 e2:SetCategory(CATEGORY_DRAW) 漏写了 CATEGORY_TOGRAVE（卡文明确包含「不是的场合，那张卡送去墓地」的处理），应补充为 CATEGORY_DRAW+CATEGORY_TOGRAVE 以确保针对送墓分类的连锁检测与 AI 判断准确
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 手动洗切己方手卡（重置抽卡/公开信息追踪状态）
		Duel.ShuffleHand(tp)
	end
end
-- ②效果辅助函数：返回固定同调素材等级 2
function c57261568.cardiansynlevel(c)
	return 2
end
-- 过滤可作为同调素材的怪兽：表侧或符合 IsFaceupEx、可成为目标同调怪兽的素材，且满足同调怪兽自身的素材过滤条件 f
function c57261568.synfilter(c,syncard,tuner,f)
	return c:IsFaceupEx() and c:IsCanBeSynchroMaterial(syncard,tuner) and (f==nil or f(c,syncard))
end
-- 递归回溯检查素材组合：将候选卡加入组合 g 后检查是否达成同调目标或可继续追加素材直至上限 maxc
function c57261568.syncheck(c,g,mg,tp,lv,syncard,minc,maxc)
	g:AddCard(c)
	local ct=g:GetCount()
	local res=c57261568.syngoal(g,tp,lv,syncard,minc,ct)
		or (ct<maxc and mg:IsExists(c57261568.syncheck,1,g,g,mg,tp,lv,syncard,minc,maxc))
	g:RemoveCard(c)
	return res
end
-- 判定同调素材组合是否合法：数量达到 minc、额外怪兽区有空位、按通常同调等级或全部视为2星的总和等于目标等级，且满足必须作为同调素材的限制
function c57261568.syngoal(g,tp,lv,syncard,minc,ct)
	-- 检查已选素材数是否不少于 minc，且解放/使用这些素材后额外区仍有可用空位
	return ct>=minc and Duel.GetLocationCountFromEx(tp,tp,g,syncard)>0
		and (g:CheckWithSumEqual(Card.GetSynchroLevel,lv,ct,ct,syncard)
			or g:CheckWithSumEqual(c57261568.cardiansynlevel,lv,ct,ct,syncard))
		-- 检查当前素材组合是否符合 EFFECT_MUST_BE_SMATERIAL 等必须成为素材的效果限制
		and aux.MustMaterialCheck(g,tp,EFFECT_MUST_BE_SMATERIAL)
end
-- ②效果的自定义同调素材目标检查：判断以自身（含）为素材能否凑出目标同调怪兽所需的等级与数量范围
function c57261568.syntg(e,syncard,f,min,max)
	local minc=min+1
	local maxc=max+1
	local c=e:GetHandler()
	local tp=syncard:GetControler()
	local lv=syncard:GetLevel()
	if lv<=c:GetLevel() and lv<=c57261568.cardiansynlevel(c) then return false end
	local g=Group.FromCards(c)
	-- 获取己方可作为同调素材的卡并按 synfilter 过滤（排除自身 c）
	local mg=Duel.GetSynchroMaterial(tp):Filter(c57261568.synfilter,c,syncard,c,f)
	return mg:IsExists(c57261568.syncheck,1,g,g,mg,tp,lv,syncard,minc,maxc)
end
-- ②效果的自定义同调素材选择操作：在满足条件的候选怪兽中逐张选择素材，最后通过 Duel.SetSynchroMaterial 提交素材组
function c57261568.synop(e,tp,eg,ep,ev,re,r,rp,syncard,f,min,max)
	local minc=min+1
	local maxc=max+1
	local c=e:GetHandler()
	local lv=syncard:GetLevel()
	local g=Group.FromCards(c)
	-- 获取己方可作为同调素材的卡并按 synfilter 过滤（排除自身 c）
	local mg=Duel.GetSynchroMaterial(tp):Filter(c57261568.synfilter,c,syncard,c,f)
	for i=1,maxc do
		local cg=mg:Filter(c57261568.syncheck,g,g,mg,tp,lv,syncard,minc,maxc)
		if cg:GetCount()==0 then break end
		local minct=1
		if c57261568.syngoal(g,tp,lv,syncard,minc,i) then
			minct=0
		end
		-- 向己方客户端发送选择提示：请选择要作为同调素材的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)  --"请选择要作为同调素材的卡"
		local sg=cg:Select(tp,minct,1,nil)
		if sg:GetCount()==0 then break end
		g:Merge(sg)
	end
	-- 将最终选定的卡片组 g 提交为本次同调召唤使用的素材
	Duel.SetSynchroMaterial(g)
end
