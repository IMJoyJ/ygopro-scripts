--花札衛－桐に鳳凰－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-桐上凤凰-」以外的自己场上1只12星「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。
-- ②：1回合1次，这张卡给与对方战斗伤害时才能发动。自己从卡组抽1张。
function c16802689.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-桐上凤凰-」以外的自己场上1只12星「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c16802689.hspcon)
	e1:SetTarget(c16802689.hsptg)
	e1:SetOperation(c16802689.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。【脚本缺陷/YGO402】：e2:SetCategory 写了 CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，但漏写了同为确认后分支处理的 +CATEGORY_TOGRAVE，会导致依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果判定漏判。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(16802689,0))  --"抽1张卡并给双方确认"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c16802689.target)
	e2:SetOperation(c16802689.operation)
	c:RegisterEffect(e2)
	-- ②：1回合1次，这张卡给与对方战斗伤害时才能发动。自己从卡组抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetCountLimit(1)
	e3:SetCondition(c16802689.drcon)
	e3:SetTarget(c16802689.drtg)
	e3:SetOperation(c16802689.drop)
	c:RegisterEffect(e3)
end
-- 过滤特殊召唤手续的解放素材：卡名含「花札卫」且等级12、不是「花札卫-桐上凤凰-」，且解放后自己有可用怪兽区（自己场上或表侧表示的卡）
function c16802689.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and c:IsLevel(12) and not c:IsCode(16802689)
		-- 确认解放该卡后自己存在可用怪兽区，且该卡在自己控制下或处于表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 判断手卡中的这张卡是否满足特殊召唤手续：检查自己是否存在可解放的符合条件怪兽
function c16802689.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 调用 CheckReleaseGroupEx 检查自己是否存在1只满足 hspfilter 且可为特殊召唤而解放的卡
	return Duel.CheckReleaseGroupEx(tp,c16802689.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 选择要解放的1只符合条件的怪兽并保存到效果的 LabelObject 中，若未选择则返回 false 取消
function c16802689.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己可用于特殊召唤解放的卡片组，并用 hspfilter 过滤出符合条件的卡
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c16802689.hspfilter,nil,tp)
	-- 向自己发送选择解放卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 执行特殊召唤手续：取出之前选择的怪兽并解放
function c16802689.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以 REASON_SPSUMMON 原因解放选中的怪兽
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果的 target：必发效果始终返回 true，设置对象玩家为自己、抽卡数量为1，并登记抽卡操作信息
function c16802689.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设为自己
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设为1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息（玩家为自己，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果处理：抽1张卡并向对方确认；中断效果后，若是「花札卫」怪兽则可选择特殊召唤，否则送去墓地，最后洗切手卡
function c16802689.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家和抽卡数量
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 尝试抽卡并确认实际抽到了卡
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 从上一次操作（抽卡）的卡片组中取得抽到的那张卡
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 向对方展示确认这张抽到的卡
		Duel.ConfirmCards(1-tp,tc)
		-- 中断当前效果，使之后的特殊召唤或送墓与前面的抽卡视为不同时处理
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			if tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 确认自己场上仍有可用的怪兽区
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 询问自己是否要特殊召唤这张「花札卫」怪兽
				and Duel.SelectYesNo(tp,aux.Stringid(16802689,1)) then  --"是否特殊召唤？"
				-- 将这张「花札卫」怪兽以表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		else
			-- 将非「花札卫」怪兽的抽到卡以效果送去墓地。【脚本缺陷/YGO402】：效果 e2 的 SetCategory 仅包含 CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，漏写了同为不确定分支处理的 CATEGORY_TOGRAVE，应补为 CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE。
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 手动洗切自己的手卡
		Duel.ShuffleHand(tp)
	end
end
-- ②效果的发动条件：战斗伤害的承受玩家不是自己（即对方）
function c16802689.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- ②效果的 target：检查自己是否可以效果抽1张卡，设置对象玩家与参数并登记抽卡操作信息
function c16802689.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能够以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设为自己
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设为1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡操作信息（玩家为自己，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理：按对象玩家与参数从卡组抽卡
function c16802689.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家和抽卡数量
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果让对象玩家抽指定数量的卡
	Duel.Draw(p,d,REASON_EFFECT)
end
