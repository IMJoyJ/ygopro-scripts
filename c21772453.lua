--花札衛－紅葉に鹿－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-枫间鹿-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以选对方场上1张魔法·陷阱卡破坏。不是的场合，那张卡送去墓地。
function c21772453.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-枫间鹿-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c21772453.hspcon)
	e1:SetTarget(c21772453.hsptg)
	e1:SetOperation(c21772453.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以选对方场上1张魔法·陷阱卡破坏。不是的场合，那张卡送去墓地。（注：e2的SetCategory漏写CATEGORY_TOGRAVE，详见id 28）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(21772453,0))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c21772453.target)
	e2:SetOperation(c21772453.operation)
	c:RegisterEffect(e2)
end
-- 定义特殊召唤手续的解放怪兽过滤函数hspfilter：筛选本卡以外的「花札卫」（0xe6）怪兽，确认解放后有可用怪兽区且属于自己控制或表侧表示
function c21772453.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and not c:IsCode(21772453)
		-- 检查解放该怪兽后自己场上仍有可用怪兽区，且该卡由自己控制或为表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 定义特殊召唤手续的条件函数hspcon：检查自己是否存在可按特殊召唤原因解放且满足hspfilter的怪兽
function c21772453.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上是否存在至少1只满足hspfilter且可因特殊召唤原因解放的怪兽
	return Duel.CheckReleaseGroupEx(tp,c21772453.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 定义特殊召唤手续的目标选择函数hsptg：让玩家选择1只满足条件的解放怪兽并记录到LabelObject
function c21772453.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上可因特殊召唤原因解放的卡组，并用hspfilter筛选
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c21772453.hspfilter,nil,tp)
	-- 向玩家发送选择提示信息「请选择要解放的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 定义特殊召唤手续的处理函数hspop：从LabelObject取出所选怪兽并解放
function c21772453.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因（REASON_SPSUMMON）解放所选怪兽
	Duel.Release(g,REASON_SPSUMMON)
end
-- 定义①效果的目标设定函数target：必发效果始终返回true，设置抽卡玩家、数量及抽卡操作信息
function c21772453.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为发动玩家tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数）设置为1
	Duel.SetTargetParam(1)
	-- 设置操作信息：预计玩家tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义破坏目标过滤函数desfilter：筛选魔法或陷阱卡
function c21772453.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 定义①效果的处理函数operation：抽1张给对方确认，若是「花札卫」怪兽则可选破坏对方1张魔陷，否则中断效果并将该卡送去墓地，最后洗切手卡
function c21772453.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息读取抽卡玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 尝试让玩家p以效果原因抽d张卡，并确认成功抽到卡
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 从上一次操作影响的卡片组中获取抽到的那1张卡
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将抽到的卡展示给对方玩家确认
		Duel.ConfirmCards(1-tp,tc)
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			-- 获取对方场上全部满足desfilter的魔法·陷阱卡
			local g=Duel.GetMatchingGroup(c21772453.desfilter,tp,0,LOCATION_ONFIELD,nil)
			-- 若对方场上存在魔法·陷阱卡，则询问发动玩家是否破坏其中1张
			if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(21772453,1)) then  --"是否选对方场上1张魔法·陷阱卡破坏？"
				-- 中断当前效果处理（使抽卡与后续破坏视为不同时处理）
				Duel.BreakEffect()
				local sg=g:Select(tp,1,1,nil)
				-- 为选中的破坏目标显示选择动画
				Duel.HintSelection(sg)
				-- 以效果原因破坏选中的1张魔法·陷阱卡
				Duel.Destroy(sg,REASON_EFFECT)
			end
		else
			-- 中断当前效果处理（使抽卡与后续送墓视为不同时处理）
			Duel.BreakEffect()
			-- 【真实脚本缺陷 YGO402】将抽到的非「花札卫」怪兽卡以效果原因送去墓地；但e2:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)漏写了CATEGORY_TOGRAVE，会导致IsHasCategory(CATEGORY_TOGRAVE)等分类检测遗漏该必发送墓分支；应补充+CATEGORY_TOGRAVE
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 手动洗切发动玩家的手卡
		Duel.ShuffleHand(tp)
	end
end
