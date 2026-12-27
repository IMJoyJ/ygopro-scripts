--花札衛－松に鶴－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-松上鹤-」以外的自己场上1只1星「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。
-- ②：这张卡进行战斗的战斗阶段结束时才能发动。自己从卡组抽1张。
function c16024176.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-松上鹤-」以外的自己场上1只1星「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c16024176.hspcon)
	e1:SetTarget(c16024176.hsptg)
	e1:SetOperation(c16024176.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。（存在真实缺陷：e2的SetCategory漏标了CATEGORY_TOGRAVE）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(16024176,0))  --"抽1张卡并给双方确认"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c16024176.target)
	e2:SetOperation(c16024176.operation)
	c:RegisterEffect(e2)
	-- ②：这张卡进行战斗的战斗阶段结束时才能发动。自己从卡组抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c16024176.drcon)
	e3:SetTarget(c16024176.drtg)
	e3:SetOperation(c16024176.drop)
	c:RegisterEffect(e3)
end
-- 特殊召唤手续的解放怪兽过滤：表侧表示或自己控制的、「花札卫-松上鹤-」以外的1星「花札卫」怪兽，且解放后有可用的怪兽区格子
function c16024176.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and c:IsLevel(1) and not c:IsCode(16024176)
		-- 检查解放该怪兽后自己怪兽区仍有空位，且该怪兽属于自己控制或处于表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续的发动条件：检查场上是否存在符合条件且可作为特殊召唤解放的怪兽
function c16024176.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查是否存在至少1只满足条件的「花札卫」怪兽可因特殊召唤解放
	return Duel.CheckReleaseGroupEx(tp,c16024176.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续的选择目标函数：让玩家从可解放的符合条件怪兽中选择1只并暂存
function c16024176.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上可因特殊召唤解放的卡片组，并按过滤条件筛选
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c16024176.hspfilter,nil,tp)
	-- 向自己发送选择要解放的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：解放刚才选中的怪兽
function c16024176.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将暂存的怪兽以特殊召唤解放的原因解放
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果的目标函数：必发效果始终返回true，设置抽卡对象玩家、数量与抽卡操作信息
function c16024176.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的操作信息为自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：抽1张并给对方确认，若是「花札卫」怪兽可选择特招，否则送去墓地，最后洗切手卡
function c16024176.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 执行效果抽1张卡，若实际抽到卡则继续后续处理
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 获取刚才抽到的那1张卡
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将该卡向对方（1-tp）确认展示
		Duel.ConfirmCards(1-tp,tc)
		-- 中断当前效果处理，使之后的特招/送墓与抽卡视为不同时处理
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			if tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 检查自己的怪兽区域是否还有空位
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 询问玩家是否要将抽到的「花札卫」怪兽特殊召唤
				and Duel.SelectYesNo(tp,aux.Stringid(16024176,1)) then  --"是否特殊召唤？"
				-- 将该「花札卫」怪兽表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		else
			-- 【真实脚本缺陷/YGO402】抽到的卡不是「花札卫」怪兽时将其送去墓地；但效果e2的SetCategory仅声明了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，漏标了CATEGORY_TOGRAVE，属于分类漏标（可能影响依赖SetCategory判定送墓效果的检测）
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 洗切自己的手卡
		Duel.ShuffleHand(tp)
	end
end
-- ②效果的发动条件：检查这张卡在本回合是否进行过战斗
function c16024176.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetBattledGroupCount()>0
end
-- ②效果的目标函数：检查自己能否抽1张卡并设置抽卡对象玩家、数量与操作信息
function c16024176.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能够从卡组抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的操作信息为自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：自己从卡组抽1张卡
function c16024176.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 执行效果抽1张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
