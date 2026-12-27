--花札衛－萩に猪－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-萩间猪-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以选对方场上1只怪兽破坏。不是的场合，那张卡送去墓地。
function c94388754.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-萩间猪-」以外的自己场上1只「花札卫」怪兽解放的场合可以特殊召唤。（注册仅在手卡生效、不可无效且不可复制的特殊召唤手续效果e1）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c94388754.hspcon)
	e1:SetTarget(c94388754.hsptg)
	e1:SetOperation(c94388754.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以选对方场上1只怪兽破坏。不是的场合，那张卡送去墓地。【缺陷提示】e2的SetCategory仅写了CATEGORY_DRAW+CATEGORY_DESTROY，遗漏了非「花札卫」分支送墓所需的CATEGORY_TOGRAVE。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(94388754,0))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c94388754.target)
	e2:SetOperation(c94388754.operation)
	c:RegisterEffect(e2)
end
-- 定义特殊召唤解放素材的过滤函数：要求是「花札卫」(0xe6)卡、卡名不是「花札卫-萩间猪-」(94388754)，解放后自己怪兽区至少有1个可用空位，且位于自己场上或为表侧表示。
function c94388754.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and not c:IsCode(94388754)
		-- 检查解放该卡后自己怪兽区域仍有可用空位，且该卡由自己控制或为表侧表示（配合CheckReleaseGroupEx兼容对手表侧可解放卡的写法）。
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 定义e1的特殊召唤条件函数：检查玩家tp是否存在至少1只满足hspfilter的可用于特殊召唤解放的怪兽。
function c94388754.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 调用Duel.CheckReleaseGroupEx检查tp场上（不从手卡）是否存在至少1只符合hspfilter的卡可作为特殊召唤的解放。
	return Duel.CheckReleaseGroupEx(tp,c94388754.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 定义e1的特殊召唤手续目标选择函数：从tp可解放的怪兽中筛选满足hspfilter的卡，提示玩家选择1只解放对象并存入LabelObject供hspop使用。
function c94388754.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取tp场上（不含手卡）用于特殊召唤解放的卡片组，并用hspfilter过滤出合法的「花札卫」怪兽。
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c94388754.hspfilter,nil,tp)
	-- 向玩家tp发送选择提示，指示接下来要选择用于解放的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 定义e1的特殊召唤手续操作函数：取出hsptg中选中的怪兽并解放。
function c94388754.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤为原因（REASON_SPSUMMON）将选中的怪兽解放。
	Duel.Release(g,REASON_SPSUMMON)
end
-- 定义e2的发动目标函数：作为必发诱发效果无发动门槛，设置抽卡对象玩家为自己、数量为1，并登记抽卡操作信息。
function c94388754.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设为tp（自己）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设为1（抽卡数量）。
	Duel.SetTargetParam(1)
	-- 登记当前连锁的抽卡操作信息（玩家tp从卡组抽1张）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义e2的效果处理函数：自己抽1张并给双方确认；若是「花札卫」怪兽则可中断效果并选对方场上1只怪兽破坏，否则中断效果并将抽到的卡送去墓地，最后洗切手卡。【缺陷提示】第68行调用Duel.SendtoGrave送墓，但e2:SetCategory未包含CATEGORY_TOGRAVE。
function c94388754.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与抽卡数量d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡，并判断是否实际抽卡成功。
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 获取本次抽卡实际抽到的那张卡。
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将抽到的卡展示给对方玩家确认。
		Duel.ConfirmCards(1-tp,tc)
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			-- 获取对方场上全部怪兽卡片组（使用aux.TRUE不加额外限制）。
			local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
			-- 检查对方场上是否存在怪兽，并询问玩家tp是否选其中1只破坏。
			if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(94388754,1)) then  --"是否选对方场上1只怪兽破坏？"
				-- 调用Duel.BreakEffect中断效果，使抽卡确认与随后的破坏视为不同时处理。
				Duel.BreakEffect()
				local sg=g:Select(tp,1,1,nil)
				-- 为选中的对方怪兽播放被选为对象（不取对象选择）的提示动画。
				Duel.HintSelection(sg)
				-- 以效果原因破坏选中的1只对方怪兽。
				Duel.Destroy(sg,REASON_EFFECT)
			end
		else
			-- 调用Duel.BreakEffect中断效果，使抽卡确认与随后的送墓视为不同时处理。
			Duel.BreakEffect()
			-- 【真实缺陷 / YGO402】此处以效果原因将抽到的非「花札卫」卡送去墓地，但e2的SetCategory仅设置了CATEGORY_DRAW+CATEGORY_DESTROY，遗漏了CATEGORY_TOGRAVE。这会导致依赖GetCategory/IsHasCategory检测送墓分类的效果或工具无法正确识别e2（应改为CATEGORY_DRAW+CATEGORY_DESTROY+CATEGORY_TOGRAVE）。
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 洗切玩家tp的手卡（重置洗卡检测状态）。
		Duel.ShuffleHand(tp)
	end
end
