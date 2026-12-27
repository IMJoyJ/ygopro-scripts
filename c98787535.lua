--溟界の昏闇－アレート
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在墓地存在的场合，把自己场上1只怪兽解放才能发动。这张卡特殊召唤。那之后，对方可以从自身墓地选1只怪兽加入手卡。
-- ②：这张卡特殊召唤成功的场合，从除外的自己怪兽之中以包含爬虫类族怪兽的2只怪兽为对象才能发动。那些怪兽回到墓地。
function c98787535.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡在墓地存在的场合，把自己场上1只怪兽解放才能发动。这张卡特殊召唤。那之后，对方可以从自身墓地选1只怪兽加入手卡。（【真实缺陷/YGO402】e1:SetCategory 漏写 CATEGORY_TOHAND，且第51行存在 YGO390 问题，详见第51行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98787535,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,98787535)
	e1:SetCost(c98787535.spcost)
	e1:SetTarget(c98787535.sptg)
	e1:SetOperation(c98787535.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡特殊召唤成功的场合，从除外的自己怪兽之中以包含爬虫类族怪兽的2只怪兽为对象才能发动。那些怪兽回到墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98787535,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,98787536)
	e2:SetTarget(c98787535.rgtg)
	e2:SetOperation(c98787535.rgop)
	c:RegisterEffect(e2)
end
-- 定义发动代价函数，检查并解放自己场上1只解放后能腾出主怪兽区空位的怪兽
function c98787535.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上可解放的怪兽卡片组
	local g=Duel.GetReleaseGroup(tp)
	-- 发动检查：确认存在1只解放后能保证主怪兽区仍有空位可特召自身的怪兽
	if chk==0 then return g:CheckSubGroup(aux.mzctcheckrel,1,1,tp) end
	-- 向己方玩家发送选择提示信息“请选择要解放的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 从可解放怪兽中选择1只满足 aux.mzctcheckrel 条件的怪兽
	local rg=g:SelectSubGroup(tp,aux.mzctcheckrel,false,1,1,tp)
	-- 若所选怪兽依赖类似「暗影敌托邦」的代替解放效果，扣除其使用次数
	aux.UseExtraReleaseCount(rg,tp)
	-- 将所选怪兽作为发动代价解放
	Duel.Release(rg,REASON_COST)
end
-- 定义发动检查与操作信息设置函数，确认墓地的自身可被特殊召唤
function c98787535.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：特殊召唤墓地的这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义对方墓地回收过滤函数，筛选可加入对方手卡的怪兽
function c98787535.thfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand(1-tp)
end
-- 定义效果处理函数，特殊召唤自身后由对方决定是否从自身墓地选1只怪兽加入手卡
function c98787535.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果保持联系并成功表侧表示特殊召唤到自己场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 确认对方墓地至少存在1只不受王家长眠之谷影响的合法怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c98787535.thfilter),tp,0,LOCATION_GRAVE,1,nil,tp)
		-- 询问对方是否从自身墓地选1只怪兽加入手卡
		and Duel.SelectYesNo(1-tp,aux.Stringid(98787535,2)) then  --"是否从墓地选怪兽加入手卡？"
		-- 中断当前效果，使后续对方回收处理与自身特召视为不同时处理
		Duel.BreakEffect()
		-- 向对方玩家发送选择提示信息“请选择要加入手牌的卡”
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 由对方从自身墓地选择1只不受王家长眠之谷影响的怪兽
		local g=Duel.SelectMatchingCard(1-tp,aux.NecroValleyFilter(c98787535.thfilter),tp,0,LOCATION_GRAVE,1,1,nil,tp)
		-- 将对方选择的怪兽加入其手卡。【真实缺陷/YGO390】Duel.SendtoHand(g,nil,REASON_EFFECT) 漏传第4参数 1-tp；据 ocgcore/libduel.cpp，省略第4参数时 reason_player 默认为效果发动者 tp 而非实际执行检索/回收的对方 1-tp，虽滤器已写 IsAbleToHand(1-tp)，仍应改为 Duel.SendtoHand(g,nil,REASON_EFFECT,1-tp)。【真实缺陷/YGO402】本效果 e1 第9行 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION，漏写了 CATEGORY_TOHAND，建议补上 CATEGORY_TOHAND。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向发动方玩家展示对方加入手卡的怪兽
		Duel.ConfirmCards(tp,g)
	end
end
-- 定义回墓对象过滤函数，筛选自己除外区中表侧表示且可成为对象的怪兽
function c98787535.rgfilter(c,e)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsCanBeEffectTarget(e)
end
-- 定义选组校验函数，要求所选2只怪兽中至少包含1只爬虫类族怪兽
function c98787535.fselect(g)
	return g:IsExists(Card.IsRace,1,nil,RACE_REPTILE)
end
-- 定义发动目标检查函数，从自己除外区选择包含爬虫类族在内的2只表侧怪兽作为对象
function c98787535.rgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己除外区所有满足 rgfilter 的怪兽卡片组
	local g=Duel.GetMatchingGroup(c98787535.rgfilter,tp,LOCATION_REMOVED,0,nil,e)
	if chk==0 then return g:CheckSubGroup(c98787535.fselect,2,2) end
	-- 向己方玩家发送选择提示信息“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,c98787535.fselect,false,2,2)
	-- 将选中的2只除外怪兽设置为当前连锁的对象
	Duel.SetTargetCard(sg)
	-- 登记操作信息：将所选的2只除外怪兽送回墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,sg,2,0,0)
end
-- 定义效果处理函数，将仍与效果保持联系的对象怪兽送回墓地
function c98787535.rgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对象卡片组并筛选仍与当前效果保持联系的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #g>0 then
		-- 以效果并带有返回墓地原因（REASON_RETURN）将目标怪兽送回墓地
		Duel.SendtoGrave(g,REASON_EFFECT+REASON_RETURN)
	end
end
