--竜剣士ラスターP
-- 效果：
-- ←5 【灵摆】 5→
-- ①：1回合1次，另一边的自己的灵摆区域有卡存在的场合才能发动。那张卡破坏，那1张同名卡从卡组加入手卡。
-- 【怪兽效果】
-- 不能用这张卡为素材把「龙剑士」怪兽以外的融合·同调·超量怪兽特殊召唤。
function c92746535.initial_effect(c)
	-- 为灵摆怪兽 c 添加灵摆属性（包括灵摆召唤与在灵摆区域作为魔法卡发动的基础效果）
	aux.EnablePendulumAttribute(c)
	-- ①：1回合1次，另一边的自己的灵摆区域有卡存在的场合才能发动。那张卡破坏，那1张同名卡从卡组加入手卡。【缺陷：第10行 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH) 漏写了 CATEGORY_DESTROY，见 id 15】
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c92746535.thcon)
	e2:SetTarget(c92746535.thtg)
	e2:SetOperation(c92746535.thop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】不能用这张卡为素材把「龙剑士」怪兽以外的融合·同调·超量怪兽特殊召唤。（e3 限制融合素材，e4/e5 克隆限制同调与超量素材）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e3:SetValue(c92746535.splimit)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	c:RegisterEffect(e5)
end
-- 定义①灵摆效果的发动条件：检查自己另一边的灵摆区域是否存在卡
function c92746535.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区域中除本卡以外是否至少存在1张卡
	return Duel.IsExistingMatchingCard(nil,tp,LOCATION_PZONE,0,1,e:GetHandler())
end
-- 定义卡组检索过滤函数：卡号与被破坏卡原始卡号相同且可以加入手卡
function c92746535.thfilter(c,code)
	return c:IsCode(code) and c:IsAbleToHand()
end
-- 定义①灵摆效果的对象与操作信息：发动时检查卡组中是否存在另一边灵摆区域那张卡的同名卡，并登记破坏与从卡组加入手卡的操作信息
function c92746535.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己另一边灵摆区域的那1张卡
	local sc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,e:GetHandler())
	-- 检查自己卡组中是否存在与另一边灵摆区域卡原始卡号相同且能加入手卡的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c92746535.thfilter,tp,LOCATION_DECK,0,1,nil,sc:GetOriginalCode()) end
	-- 将另一边灵摆区域的那张卡设为本效果的关联对象（非取对象广义对象，用于处理时判定仍在场）
	Duel.SetTargetCard(sc)
	-- 登记破坏该灵摆区域卡（CATEGORY_DESTROY）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sc,1,0,0)
	-- 登记从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①灵摆效果的处理：若对象仍在场则将其破坏，破坏成功后从卡组选1张其原始卡号的同名卡加入手卡并给对方确认
function c92746535.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时设定的另一边灵摆区域对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与本效果相关联，若是则以效果原因将其破坏并判断是否破坏成功；【脚本缺陷/YGO402】真实缺陷：e2 明确包含破坏效果（thtg 已登记 CATEGORY_DESTROY 的 OperationInfo 且此处实际调用 Duel.Destroy），但第10行 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH) 漏写了 CATEGORY_DESTROY，会影响依赖 e:IsHasCategory(CATEGORY_DESTROY) 的反制/连锁/AI 判定，正确写法应改为 e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SEARCH)。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 向操作玩家 tp 发送选择要加入手卡的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组选择1张与被破坏卡原始卡号相同且可加入手卡的卡
		local g=Duel.SelectMatchingCard(tp,c92746535.thfilter,tp,LOCATION_DECK,0,1,1,nil,tc:GetOriginalCode())
		if g:GetCount()>0 then
			-- 将选中的卡以效果原因加入持有者手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 将从卡组加入手卡的卡向对方玩家确认
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- 定义素材限制值函数：若目标特殊召唤怪兽不属于「龙剑士」字段（0xc7）则返回 true 表示不能作为其素材
function c92746535.splimit(e,c)
	if not c then return false end
	return not c:IsSetCard(0xc7)
end
