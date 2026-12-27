--魔道騎竜カース・オブ・ドラゴン
--not fully implemented
-- 效果：
-- （注：暂时无法正常使用）
-- 
-- 战士族怪兽＋5星以上的龙族怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡融合召唤成功的场合，以有「龙骑士 盖亚」的卡名记述的自己墓地1张魔法·陷阱卡为对象才能发动。那张卡加入手卡。
-- ②：只要这张卡在怪兽区域存在，自己把龙族·7星怪兽融合召唤的场合，也能把自己墓地的怪兽除外作为融合素材。
function c72064891.initial_effect(c)
	-- 记录卡名记述关联：本卡文本中记述了「龙骑士 盖亚」（66889139）
	aux.AddCodeList(c,66889139)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：战士族怪兽＋5星以上的龙族怪兽（允许融合替代素材）
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR),c72064891.matfilter2,true)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡融合召唤成功的场合，以有「龙骑士 盖亚」的卡名记述的自己墓地1张魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72064891,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,72064891)
	e1:SetCondition(c72064891.thcon)
	e1:SetTarget(c72064891.thtg)
	e1:SetOperation(c72064891.thop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己把龙族·7星怪兽融合召唤的场合，也能把自己墓地的怪兽除外作为融合素材。（注：脚本标有 not fully implemented，mtval 未限制龙族·7星怪兽）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_GRAVE,0)
	e2:SetTarget(c72064891.mttg)
	e2:SetValue(c72064891.mtval)
	c:RegisterEffect(e2)
	-- 【LUA102 核查：非缺API，实为脚本动态挂载的自定义全局标志】判断 aux.fus_mat_hack_check 是否已初始化以防重复覆写融合函数（但本脚本未完成，该 hack 存在吞返回值及无差别除外等缺陷）
	if not aux.fus_mat_hack_check then
		-- 将自定义标志 aux.fus_mat_hack_check 设为 true，标记全局融合素材 hack 已挂载
		aux.fus_mat_hack_check=true
		-- 在 aux 表上动态定义自定义过滤函数：判断卡片是否带有自身控制者可适用的 EFFECT_EXTRA_FUSION_MATERIAL 效果
		function aux.fus_mat_hack_exmat_filter(c)
			return c:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,c:GetControler())
		end
		-- 备份原版全局函数 Duel.GetFusionMaterial 到全局变量 _GetFusionMaterial
		_GetFusionMaterial=Duel.GetFusionMaterial
		-- 覆写全局 Duel.GetFusionMaterial 函数（【脚本缺陷】ocgcore 原版返回 pgroupall 与 pgroupbase 两个卡片组，此覆写仅返回 1 个值，吞掉了第 2 个返回值）
		function Duel.GetFusionMaterial(tp,loc)
			if loc==nil then loc=LOCATION_HAND+LOCATION_MZONE end
			local g=_GetFusionMaterial(tp,loc)
			-- 【LUA102 核查：引用脚本第35行动态定义的自定义函数，属静态分析误报】尝试从己方额外卡组收集带 EFFECT_EXTRA_FUSION_MATERIAL 的卡并入融合素材（注：未扫墓地，墓地由 ocgcore 的 field::get_fusion_material 原生收集）
			local exg=Duel.GetMatchingGroup(aux.fus_mat_hack_exmat_filter,tp,LOCATION_EXTRA,0,nil)
			return g+exg
		end
		-- 备份原版全局函数 Duel.SendtoGrave 到全局变量 _SendtoGrave
		_SendtoGrave=Duel.SendtoGrave
		-- 覆写全局 Duel.SendtoGrave 函数，以拦截融合素材送墓操作并将墓地融合素材改为除外
		function Duel.SendtoGrave(tg,reason)
			-- 若不是“效果+融合素材”原因送墓，或传入对象不是 Group，则直接透传调用原版 _SendtoGrave
			if reason~=REASON_EFFECT+REASON_MATERIAL+REASON_FUSION or aux.GetValueType(tg)~="Group" then
				return _SendtoGrave(tg,reason)
			end
			-- 【LUA102 核查：引用脚本第35行动态定义的自定义函数，属静态分析误报】筛选处于额外卡组或墓地且带有 EFFECT_EXTRA_FUSION_MATERIAL 的第一张卡以消耗其次数限制（【脚本缺陷】仅处理 GetFirst 且未验证是否适用本卡效果）
			local tc=tg:Filter(Card.IsLocation,nil,LOCATION_EXTRA+LOCATION_GRAVE):Filter(aux.fus_mat_hack_exmat_filter,nil):GetFirst()
			if tc then
				local te=tc:IsHasEffect(EFFECT_EXTRA_FUSION_MATERIAL,tc:GetControler())
				te:UseCountLimit(tc:GetControler())
			end
			local rg=tg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
			tg:Sub(rg)
			local ct1=_SendtoGrave(tg,reason)
			-- 将筛选出的墓地融合素材以表侧除外代替送墓（【脚本缺陷】无差别除外 tg 中所有位于墓地的卡，即使并非由本卡②效果允许）
			local ct2=Duel.Remove(rg,POS_FACEUP,reason)
			return ct1+ct2
		end
	end
end
-- 融合素材2的过滤条件：等级5以上的龙族怪兽
function c72064891.matfilter2(c)
	return c:IsLevelAbove(5) and c:IsRace(RACE_DRAGON)
end
-- ①效果发动条件：自身必须是通过融合召唤出场的
function c72064891.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- ①效果取对象过滤函数：文本记述有「龙骑士 盖亚」（66889139）、可加入手卡的魔法或陷阱卡
function c72064891.thfilter(c)
	-- 判断卡片是否记述了「龙骑士 盖亚」（66889139）、属于魔法或陷阱卡且能加入手卡
	return aux.IsCodeListed(c,66889139) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ①效果目标与发动前检查：验证并选择自己墓地1张符合条件的魔法·陷阱卡为对象，设置回手操作信息
function c72064891.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c72064891.thfilter(chkc) end
	-- 发动前检查自己墓地是否存在至少1张满足 thfilter 的对象卡
	if chk==0 then return Duel.IsExistingTarget(c72064891.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方从墓地选择1张满足 thfilter 的卡作为发动对象
	local g=Duel.SelectTarget(tp,c72064891.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置回手操作信息：目标为选中的对象卡 g，数量为1
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果处理：若对象卡仍与本效果有联系，则将其加入手卡
function c72064891.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁时选择的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将该对象卡加入其持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果目标范围过滤：墓地中可被除外的怪兽卡
function c72064891.mttg(e,c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ②效果值函数：【脚本未完成缺陷】此处直接返回 true，未按卡文限定“自己把龙族·7星怪兽融合召唤的场合”，导致本卡在场时任何融合召唤都会误把墓地怪兽当作可用素材
function c72064891.mtval(e,c)
	if not c then return true end
	return true
end
